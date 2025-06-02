import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/package_booking_service_list_Page.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/provider/get_user_package_bookings_provider.dart';
import 'add_task.dart';

class ServicesList extends ConsumerStatefulWidget {
   ServicesList({required this.tagId,required this.categoryId,super.key});
  int categoryId;
  int? tagId;

  @override
  ConsumerState<ServicesList> createState() => _ServicesListState();
}

class _ServicesListState extends ConsumerState<ServicesList> {
  final Map<int, bool> _loadingStates = {};

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(fetchServicesAndPackageProvider((categoryId: widget.categoryId,tagId: widget.tagId)));

    return servicesAsync.when(
      data: (services) {
        if (services.isEmpty) {
          return const Center(child: Text('No services found'));
        }
        return ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: services.length,
          shrinkWrap: true,
          itemBuilder: (context, index) {
            final service = services[index];
            final isLoading = _loadingStates[service.id] ?? false;
            return CategoryServiceCard(
              isLoading: isLoading,
              onViewDetailsTap: () {
                ref.read(bookingProvider.notifier).reset();
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) =>  TaskDetailsScreen(service: service,),
                );
              },
              onAddTaskTap: () async {
                setState(() {
                  _loadingStates[service.id!] = true;
                });
                try {
                  if(service.type == "PACKAGE" ){
                    final result = await ref.read(taskRepositoryProvider).bookPackageApi(packageId: service.id!);
                    result.fold(
                          (f) {
                            print("Package booking failed: ${f.message}");
                            setState(() {
                              _loadingStates[service.id!] = false;
                            });
                          },
                          (bookingId) {
                            ref.invalidate(getUserPackageBookingsProvider);
                            print("Package booked successfully! Booking ID: $bookingId");
                            setState(() {
                              _loadingStates[service.id!] = false;
                            });
                            Navigator.push(context, MaterialPageRoute(builder: (context)=>PackageServicesListPage(
                              packageBookingId: bookingId,
                              service: service,
                            ) ));
                          }
                    );
                  }
                  else if(service.pricingType == "QUESTION_BASED") {
                    ref.read(bookingProvider.notifier).reset();
                    setState(() {
                      _loadingStates[service.id!] = false;
                    });
                    showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) =>   CommonBottomSheet(
                      child: DynamicQuestionnaireWidget(
                        service: service,
                          categoryId: widget.categoryId,
                          serviceName: service.name ?? '-', serviceId: service.id ?? -999),
                      //Express Cleaning
                    ),
                  );
                  } else {
                    await AddTaskModelSheet.showConditionally(
                      context: context,
                      ref: ref,
                      service: service,
                    );
                    setState(() {
                      _loadingStates[service.id!] = false;
                    });
                  }
                } catch (e) {
                  setState(() {
                    _loadingStates[service.id!] = false;
                  });
                  print("Error in onAddTaskTap: $e");
                }
              },
              service: service,
            );
          },
          separatorBuilder: (BuildContext context, int index) {
            return verticalSpaceRegular;
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) {
        return Center(
          child: Text('Error:::::: ${error.toString()}'),
        );
      },
    );
  }
}
