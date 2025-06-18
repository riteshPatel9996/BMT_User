import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/package_booking_service_list_Page.dart';
import 'package:bookmytask/feature/task/screens/task_details_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/task/widgets/dynamic_questionnaire.dart';
import 'package:bookmytask/feature/task/widgets/service_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/widgets/symmetric_padding.dart';
import '../../../task/providers/booking_notifier.dart';

class BookPackageServices extends ConsumerStatefulWidget {
  BookPackageServices(
      {required this.packageId,
      required this.packageBookingId,
      required this.categoryId,
      super.key});
  int packageId;
  int categoryId;
  int packageBookingId;

  @override
  ConsumerState<BookPackageServices> createState() =>
      _BookPackageServicesState();
}

class _BookPackageServicesState extends ConsumerState<BookPackageServices> {
  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(fetchAvailableServicesForPackageProvider((
      packageId: widget.packageId,
      categoryId: widget.categoryId,
      packageBookingId: widget.packageBookingId
    )));
    return Scaffold(
      body: SymmetricPadding(
        vertical: 24,
        horizontal: 16,
        child: SafeArea(
          child: Column(
            children: [
              Row(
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
                            //   if (service.type == "PACKAGE") {
                            //                               final result = await ref
                            //                                   .read(taskRepositoryProvider)
                            //                                   .bookPackageApi(packageId: service.id!);
                            //                               result.fold(
                            //                                   (f) => print(
                            //                                       "Package booking failed: ${f.message}"),
                            //                                   (bookingId) {
                            //                                 ref.invalidate(getUserPackageBookingsProvider);
                            //                                 ScaffoldMessenger.of(context).showSnackBar(
                            //                                   const SnackBar(
                            //                                     content:
                            //                                         Text("Package booked Successfully"),
                            //                                     backgroundColor: Colors.red,
                            //                                     behavior: SnackBarBehavior.floating,
                            //                                   ),
                            //                                 );
                            //                                 print(
                            //                                     "Package booked successfully! Booking ID: $bookingId");
                            //                                 Navigator.push(
                            //                                     context,
                            //                                     MaterialPageRoute(
                            //                                         builder: (context) =>
                            //                                             PackageServicesListPage(
                            //                                               packageBookingId: bookingId,
                            //                                               service: service,
                            //                                             )));
                            //                               });
                            //                             }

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
                                      serviceId: service.id ?? -999),
                                ),
                              );
                            } else {
                              // await AddTaskModelSheet.showConditionally(
                              //   categoryId: widget.categoryId,
                              //   context: context,
                              //   ref: ref,
                              //   service: service,
                              // );
                              ref.read(taskServiceProvider).addTask(service, widget.categoryId, context, ref);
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
      ),
    );
  }
}
