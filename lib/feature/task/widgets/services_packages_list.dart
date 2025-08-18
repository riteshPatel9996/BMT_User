import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_widget.dart';
import 'package:bookmytask/feature/home/providers/search_provider.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';

class ServicesList extends ConsumerStatefulWidget {
  ServicesList({required this.tagId, required this.categoryId, super.key});
  int categoryId;
  int? tagId;

  @override
  ConsumerState<ServicesList> createState() => _ServicesListState();
}

class _ServicesListState extends ConsumerState<ServicesList> {
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final isMobileDevice = ref.watch(checkDeviceProvider);
    final selectedSearchResult = ref.watch(selectedSearchResultProvider);
    final servicesAsync = ref.watch(fetchServicesAndPackageProvider((categoryId: widget.categoryId, tagId: widget.tagId)));
    
    return servicesAsync.when(
      data: (services) {
        if (services.isEmpty) {
          return const Center(child: Text('No services found'));
        }

        // Filter services based on selectedSearchResult
        List<ServiceModel> filteredServices = services;
        if (selectedSearchResult != null) {
          final searchType = selectedSearchResult['type'] as String?;
          final searchId = selectedSearchResult['id'] as int?;
          
          if (searchType != null && searchId != null) {
            filteredServices = services.where((service) {
              if (searchType == 'service') {
                return service.id == searchId;
              } else if (searchType == 'package') {
                return service.id == searchId;
              }
              return false;
            }).toList();
          }
        }

        if (filteredServices.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(32.0),
              child: Text('No matching service found'),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredServices.length,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                final service = filteredServices[index];
                // Get service-specific loading state
                final isServiceLoading = service.id != null ? ref.watch(serviceLoadingProvider)[service.id!] ?? false: false;
                return CategoryServiceCard(
                  isLoading: isServiceLoading,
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
                    if (service.packageSubtype == 'ENQUIRY') {
                      await enquireNow(
                        context,
                        ref,
                        serviceId: service.id ?? 0,
                        serviceName: service.name ?? '',
                        serviceDescription: service.description ?? '',
                        flowId: service.flowId ?? 0,
                      );
                    } else {
                      ref
                          .read(taskServiceProvider)
                          .addTask(service, widget.categoryId, context, ref);
                    }
                  },
                  service: service,
                );
              },
              separatorBuilder: (BuildContext context, int index) {
                return verticalSpaceRegular;
              },
            ),
          ],
        );
      },
      loading: () => const Center(
          child: CircularProgressIndicator(
        color: AppColors.primary,
      )),
      error: (error, stackTrace) {
        return Center(
          child: Text('Error:::::: ${error.toString()}'),
        );
      },
    );
  }
}
