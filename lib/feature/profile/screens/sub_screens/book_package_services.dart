import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/screens/cart_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/symmetric_padding.dart';
import '../../../task/providers/booking_notifier.dart';

class CategoryServiceListScreen extends ConsumerStatefulWidget {
  CategoryServiceListScreen(
      {required this.packageId,
      required this.packageBookingId,
      required this.categoryId,
      super.key});
  int packageId;
  int categoryId;
  int packageBookingId;

  @override
  ConsumerState<CategoryServiceListScreen> createState() =>
      _CategoryServiceListScreenState();
}

class _CategoryServiceListScreenState
    extends ConsumerState<CategoryServiceListScreen> {
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);
    final servicesAsync = ref.watch(fetchAvailableServicesForPackageProvider((
      packageId: widget.packageId,
      categoryId: widget.categoryId,
      packageBookingId: widget.packageBookingId
    )));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            verticalSpaceMedium,
            SymmetricPadding(
              horizontal: 16,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                  ),
                  horizontalSpaceTiny,
                  Text(
                    "Book Package Services",
                    style: appTextTheme.titleSmall,
                  ),
                ],
              ),
            ),
            verticalSpaceMedium,
            servicesAsync.when(
              data: (services) {
                if (services.isEmpty) {
                  return Expanded(
                      child: Center(
                          child: Text(
                    'No services found',
                    style: appTextTheme.labelMedium
                        ?.copyWith(color: AppColors.primary),
                  )));
                }
                return Expanded(
                  child: ListView.separated(
                    itemCount: services.length,
                    itemBuilder: (context, index) {
                      final service = services[index];
                      return CategoryServiceCard(
                        onViewDetailsTap: () {
                          ref.read(bookingProvider.notifier).reset();
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => TaskDetailsScreen(
                              categoryId: widget.categoryId,
                              service: service,
                            ),
                          );
                        },
                        onAddTaskTap: () async {
                          if (service.pricingType == "QUESTION_BASED") {
                            ref.read(bookingProvider.notifier).reset();
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => CommonBottomSheet(
                                child: DynamicQuestionnaireWidget(
                                  service: service,
                                  categoryId: widget.categoryId,
                                  serviceName: service.name ?? '-',
                                  serviceId: service.id ?? -999,
                                  packageId: widget.packageId,
                                  packageBookingId: widget.packageBookingId,
                                  isPackageServiceBooking: true,
                                ),
                              ),
                            );
                          } else {
                            // Use the improved addTask method which handles addons checking internally
                            ref.read(taskServiceProvider).addTask(
                                  isMobileDevice,
                                  isMobile,
                                  isTablet,
                                  service,
                                  widget.categoryId,
                                  context,
                                  ref,    
                                  packageId: widget.packageId,
                                  packageBookingId: widget.packageBookingId,
                                  isPackageServiceBooking: true,
                                );
                          }
                        },
                        service: service,
                      );
                    },
                    separatorBuilder: (BuildContext context, int index) {
                      return verticalSpaceRegular;
                    },
                  ),
                );
              },
              loading: () => const Expanded(
                  child: Center(child: CircularProgressIndicator())),
              error: (error, stackTrace) {
                return Expanded(
                  child: Center(
                    child: Text('Error:::::: ${error.toString()}'),
                  ),
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
