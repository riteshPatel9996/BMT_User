import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/cart/providers/cart_notifier.dart';
import 'package:bookmytask/feature/enquiry/enquiry_widget.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/screens/sub_screen/task_details_screen.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:bookmytask/core/provider/guest_login_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ServiceDataList extends ConsumerStatefulWidget {
  const ServiceDataList({
    super.key,
    required this.services,
    required this.categoryId,
  });
  final List<ServiceModel> services;
  final int categoryId;

  @override
  ConsumerState<ServiceDataList> createState() => _ServiceDataListState();
}

class _ServiceDataListState extends ConsumerState<ServiceDataList> {
  final ValueNotifier<int?> loadingServiceId = ValueNotifier<int?>(null);

  @override
  void dispose() {
    loadingServiceId.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.services.length,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            final service = widget.services[index];
            return ValueListenableBuilder<int?>(
              valueListenable: loadingServiceId,
              builder: (context, currentLoadingServiceId, child) {
                final isThisServiceLoading =
                    currentLoadingServiceId == service.id;

                return CategoryServiceCard(
                  isLoading: isThisServiceLoading,
                  onViewDetailsTap: () {
                    if (AuthGuard.requireAuth(context, ref)) {
                      ref.read(bookingProvider.notifier).reset();
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => TaskDetailsScreen(
                          service: service,
                        ),
                      );
                    }
                  },
                  onAddTaskTap: isThisServiceLoading
                      ? () {}
                      : () {
                          if (!AuthGuard.requireAuth(context, ref)) {
                            return;
                          }
                          if (service.packageSubtype == 'ENQUIRY') {
                            enquireNow(
                              context,
                              ref,
                              serviceId: service.id ?? 0,
                              serviceName: service.name ?? '',
                              serviceDescription: service.description ?? '',
                              flowId: service.flowId ?? 0,
                            );
                          } else {
                            addServiceToCart(service, context);
                          }
                        },
                  service: service,
                );
              },
            );
          },
          separatorBuilder: (BuildContext context, int index) {
            return verticalSpaceRegular;
          },
        ),
      ],
    );
  }

  void addServiceToCart(ServiceModel service, BuildContext context) async {
    if (service.id == null) return;

    try {
      loadingServiceId.value = service.id;

      // Check if service needs dynamic questionnaire
      bool needsDynamicQuestions = (service.pricingType == "QUESTION_BASED" ||
          (service.type == "PACKAGE" &&
              service.packageSubtype == "LINKED_TO_SERVICE"));

      if (needsDynamicQuestions) {
        // Show questionnaire with isFromHome: false
        ref
            .read(cartNotifierProvider.notifier)
            .showDynamicQuestionnaireFromCategory(
              service: service,
              context: context,
              packageId: service.type == "PACKAGE" ? service.id : null,
            );
      } else {
        // No questions, add to cart directly
        await ref.read(cartNotifierProvider.notifier).addToCart(
              service: service,
              context: context,
              packageId: service.type == "PACKAGE" ? service.id : null,
              packageBookingId: null,
              isPackageServiceBooking: false,
              isFromTaskDetails: false,
              isFromHome: false,
            );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add service: $e')),
        );
      }
    } finally {
      if (mounted) {
        loadingServiceId.value = null;
      }
    }
  }
}
