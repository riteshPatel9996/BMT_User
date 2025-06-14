import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/service_provider.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/providers/questionnaire_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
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
                  builder: (context) =>  TaskDetailsScreen(
                    categoryId: widget.categoryId,
                    service: service,),
                );
              },
              onAddTaskTap: () async {
                setState(() {
                  _loadingStates[service.id!] = true;
                });

                if(service.pricingType == "QUESTION_BASED" || (service.type=="PACKAGE"&&service.packageSubtype=="LINKED_TO_SERVICE")) {
                  ref.read(bookingProvider.notifier).reset();
                  
                  try {
                    int serviceIdToUse = service.id!;
                    String serviceNameToUse = service.name ?? '-';
                    // If it's a package, fetch the actual service ID from the package
                    if (service.type == "PACKAGE" && service.packageSubtype == "LINKED_TO_SERVICE") {
                      serviceIdToUse = await ref.read(fetchServiceIdForPackageProvider(service.id!).future);
                    }
                    
                    setState(() {
                      _loadingStates[service.id!] = false;
                    });
                    
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => CommonBottomSheet(
                        child: DynamicQuestionnaireWidget(
                          service: service,
                          categoryId: widget.categoryId,
                          serviceName: serviceNameToUse,
                          serviceId: serviceIdToUse,
                        ),
                      ),
                    );
                  } catch (e) {
                    setState(() {
                      _loadingStates[service.id!] = false;
                    });
                    // Handle error - show a snackbar
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error loading package details: $e')),
                    );
                  }
                } else {
                  await AddTaskModelSheet.showConditionally(
                    context: context,
                    ref: ref,
                    service: service,
                    categoryId: widget.categoryId,
                  );
                  setState(() {
                    _loadingStates[service.id!] = false;
                  });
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
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary,)),
      error: (error, stackTrace) {
        return Center(
          child: Text('Error:::::: ${error.toString()}'),
        );
      },
    );
  }
}

//           if(service.type == "PACKAGE" ){
//                     final result = await ref.read(taskRepositoryProvider).bookPackageApi(packageId: service.id!);
//                     result.fold(
//                           (f) {
//                             print("Package booking failed: ${f.message}");
//                             setState(() {
//                               _loadingStates[service.id!] = false;
//                             });
//                           },
//                           (bookingId) {
//                             ref.invalidate(getUserPackageBookingsProvider);
//                             print("Package booked successfully! Booking ID: $bookingId");
//                             setState(() {
//                               _loadingStates[service.id!] = false;
//                             });
//                             Navigator.push(context, MaterialPageRoute(builder: (context)=>PackageServicesListPage(
//                               packageBookingId: bookingId,
//                               service: service,
//                             ) ));
//                           }
//                     );
//                   }

