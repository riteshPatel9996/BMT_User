import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/model/service_booking_model.dart';
import 'package:bookmytask/feature/profile/shimmer/plan_detail_shimmer.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/select_category_service_sheet.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/cart_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/models/addons_model.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../../task/models/user_package.dart';
import '../../../shimmer/booking_card_shimmer.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/contact_details_widget.dart';

@RoutePage()
class PlanDetailsPage extends ConsumerStatefulWidget {
  const PlanDetailsPage({
    super.key,
    required this.packageBookingId,
  });
  final int packageBookingId;

  @override
  ConsumerState<PlanDetailsPage> createState() => _PlanDetailsPageState();
}

class _PlanDetailsPageState extends ConsumerState<PlanDetailsPage> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  Future<void> _refreshBookings() async {
    // First refresh the package booking details
    final packageBookingResult = await ref.refresh(
        fetchPackageBookingDetailProvider(widget.packageBookingId)
            .future);

    if (packageBookingResult.isNotEmpty) {
      final packageId = packageBookingResult.first.package?.id;
      if (packageId != null) {
        await ref.refresh(
            fetchAllServiceBookingProfileProvider(widget.packageBookingId)
                .future);
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  Future<void> _handleRenewPackage(UserPackage userPackage) async {
    if (_isLoadingNotifier.value) return;
    _isLoadingNotifier.value = true;

    try {
      final packageType = userPackage.package?.packageType;
      final optionId = userPackage.selectedServiceOptionId;
      
      if (packageType == 'LINKED_TO_SERVICE' || packageType == 'DIRECT') {
        // For linked or direct packages, fetch the associated service
        final result = await ref
            .read(taskRepositoryProvider)
            .fetchServiceById(userPackage.package!.serviceId!);

        result.fold((error) {
          _isLoadingNotifier.value = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${error.message}')),
          );
        }, (service) async {
          // Check if service has addons
          final hasAddons = !(await ref.read(taskServiceProvider).shouldSkipAddOnsStep(service));
          
          if (hasAddons) {
            // Show AddTaskModelSheet first
            List<AddOnModel>? addons;
            if (kIsWeb) {
              addons = await showDialog<List<AddOnModel>>(
                context: context,
                builder: (context) => CommonWebModalSheet(
                  child: IntrinsicWidth(
                    child: IntrinsicHeight(
                      child: AddTaskModelSheet(
                        service: service,
                        isYourTaskList: false,
                        categoryId: userPackage.package!.categoryIds?.isNotEmpty == true ? 
                                  userPackage.package!.categoryIds!.first : 1,
                        packageId: userPackage.package!.id,
                        packageBookingId: null,
                        isPackageServiceBooking: false,
                        optionId: optionId,
                      ),
                    ),
                  ),
                ),
              );
            } else {
              addons = await showModalBottomSheet<List<AddOnModel>>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => AddTaskModelSheet(
                  service: service,
                  isYourTaskList: false,
                  categoryId: userPackage.package!.categoryIds?.isNotEmpty == true ? 
                            userPackage.package!.categoryIds!.first : 1,
                  packageId: userPackage.package!.id,
                  packageBookingId: null,
                  isPackageServiceBooking: false,
                  optionId: optionId,
                ),
              );
            }

            if (addons != null) {
              // For renewal, we need to book the package directly
              await ref.read(taskServiceProvider).updatePriceBreakdown(
                serviceId: service.id.toString(),
                optionId: optionId,
                isFromPackage: true,
                packageId: userPackage.package!.id,
                isPackageServiceBooking: false,
              );

              if (mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CartPage(
                      optionId: optionId,
                      service: service,
                      selectedAddons: addons,
                      canEditAddons: true,
                      packageId: userPackage.package!.id ?? (true ? service.id : null),
                      isFromPackage: true,
                      categoryId: userPackage.package!.categoryIds?.isNotEmpty == true ? 
                                userPackage.package!.categoryIds!.first : 1,
                      packageBookingId: null,
                      isPackageServiceBooking: false,
                    ),
                  ),
                );
              }
            }
          } else {
            // No addons, proceed with normal flow
            await ref.read(taskServiceProvider).updatePriceBreakdown(
              serviceId: service.id.toString(),
              optionId: optionId,
              isFromPackage: true,
              packageId: userPackage.package!.id,
              isPackageServiceBooking: false,
            );

            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartPage(
                    optionId: optionId,
                    service: service,
                    selectedAddons: [],
                    canEditAddons: false,
                    packageId: userPackage.package!.id ?? (true ? service.id : null),
                    isFromPackage: true,
                    categoryId: userPackage.package!.categoryIds?.isNotEmpty == true ? 
                              userPackage.package!.categoryIds!.first : 1,
                    packageBookingId: null,
                    isPackageServiceBooking: false,
                  ),
                ),
              );
            }
          }
          
          _isLoadingNotifier.value = false;
        });
      } else {
        // For multi-service packages, create a ServiceModel from package data
        final service = ServiceModel(
          id: userPackage.package!.id,
          name: userPackage.package!.name,
          type: "PACKAGE",
        );
        
        await ref.read(taskServiceProvider).updatePriceBreakdown(
          serviceId: service.id.toString(),
          optionId: null,
          isFromPackage: true,
          packageId: userPackage.package!.id,
          isPackageServiceBooking: false,
        );

        if (mounted) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => CartPage(
                service: service,
                selectedAddons: null,
                canEditAddons: false,
                packageId: userPackage.package!.id ?? (true ? service.id : null),
                isFromPackage: true,
                categoryId: userPackage.package!.categoryIds?.isNotEmpty == true ? 
                          userPackage.package!.categoryIds!.first : 1,
                packageBookingId: null,
                isPackageServiceBooking: false,
              ),
            ),
          );
        }
        _isLoadingNotifier.value = false;
      }
    } catch (e) {
      _isLoadingNotifier.value = false;
      print('Error in _handleRenewPackage: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error renewing package: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingService =
        ref.watch(fetchPackageBookingDetailProvider(widget.packageBookingId));
    
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshBookings,
                color: AppColors.primary,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child:
                  bookingService.when(
                    data: (data) {
                      if (data.isEmpty) {
                        return const Center(
                          child: Text('No booking details found.'),
                        );
                      }
                      final userPackage = data.first;
                      final expiryDate = userPackage.expiryAt;
                      final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
                      final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
                                       (userPackage.secondaryTotal != null &&
                                        userPackage.secondaryUsed != null &&
                                        userPackage.secondaryTotal == userPackage.secondaryUsed);

                      // Determine status text and color
                      String statusText;
                      Color statusColor;
                      if (isExpired) {
                        statusText = "Expired";
                        statusColor = Colors.red;
                      } else if (isCompleted) {
                        statusText = "Completed";
                        statusColor = Colors.green;
                      } else {
                        statusText = "Active";
                        statusColor = const Color(0xFF6A6A6A);
                      }

                      return SymmetricPadding(
                        vertical: 24,
                        horizontal: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                InkWell(
                                  onTap: () => Navigator.pop(context),
                                  child: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    size: 20,
                                  ),
                                ),
                                Text(
                                  "Booking #${userPackage.id}",
                                  style: appTextTheme.titleSmall,
                                ),
                                const Spacer(),
                                Text(
                                  statusText,
                                  style: appTextTheme.titleSmall?.copyWith(
                                    color: statusColor,
                                  ),
                                ),
                              ],
                            ),
                            verticalSpaceMedium,
                            Text(
                              userPackage.package?.name ??
                                  "Quarterly maintenance package",
                              style: appTextTheme.bodyMedium
                                  ?.copyWith(color: AppColors.primary),
                            ),
                            verticalSpaceRegular,
                            Text(
                              userPackage.package?.categoryNames?.join(' / ') ?? '',
                              style: appTextTheme.displaySmall
                                  ?.copyWith(color: const Color(0xff6A6A6A)),
                            ),
                            verticalSpaceMedium,
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 24),
                              decoration: BoxDecoration(
                                color: isExpired ? const Color(0xffFF9800) : const Color(0XFFF2F2F2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (!isExpired) ...[
                                        Text(
                                          (userPackage.pricingBreakdown
                                                      ?.total ??
                                                  0)
                                              .toString(),
                                          style: appTextTheme.headlineSmall?.copyWith(
                                              color: const Color(0xff6A6A6A)),
                                        ),
                                      ],
                                      if (isExpired) ...[
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Expired on ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
                                              style: appTextTheme.headlineSmall?.copyWith(
                                                  color: Colors.red),
                                            ),
                                            verticalSpaceRegular,
                                            Text("You saved ₹xxxx with this package!",
                                                style: appTextTheme.bodyMedium?.copyWith(
                                                    color: Colors.white)),
                                          ],
                                        ),
                                      ] else ...[
                                        Text(
                                          isCompleted
                                              ? "Completed on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                                              : "Valid until ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
                                          style: appTextTheme.headlineSmall?.copyWith(
                                              color: isCompleted ? Colors.green : const Color(0xff6A6A6A)),
                                        ),
                                      ],
                                    ],
                                  ),
                                  if (!isExpired) ...[
                                    verticalSpaceSmall,
                                    ProgressIndicatorBar(
                                        isFromPackageDetail: true,
                                        primaryTotal: userPackage.primaryTotal ?? 0,
                                        primaryUsed: userPackage.primaryUsed ?? 0,
                                        primaryUnit: userPackage.primaryUnit ?? "",
                                        secondaryTotal: userPackage.secondaryTotal,
                                        secondaryUnit: userPackage.secondaryUnit,
                                        secondaryUsed: userPackage.secondaryUsed,
                                        date: userPackage.expiryAt ?? DateTime.now()),
                                  ],
                                ],
                              ),
                            ),
                            verticalSpaceMedium,
                            const ClubCard(),
                            verticalSpaceMedium,
                            // Fetch and display service bookings for this package
                            FutureBuilder<List<ServiceBookingModel>>(
                              future: ref.watch(fetchAllServiceBookingProfileProvider(userPackage.id).future),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) {
                                  return const PlanDetailShimmer();
                                }
                                if (snapshot.hasError) {
                                  return Text('Error loading service bookings: ${snapshot.error}');
                                }
                                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                                  return Center(
                                    child: Text(
                                      'No booked services found.',
                                      style: appTextTheme.labelMedium
                                          ?.copyWith(color: AppColors.primary),
                                    ),
                                  );
                                }
                                return ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  scrollDirection: Axis.vertical,
                                  itemCount: snapshot.data!.length,
                                  itemBuilder: (context, index) {
                                    final booking = snapshot.data![index];
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: BookingCard(
                                        booking: booking,
                                        isPlanExpiredOrCompleted: isExpired || isCompleted,
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                    error: (er, st) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Error loading booking details: ${er.toString()}',
                          style: appTextTheme.labelMedium?.copyWith(color: Colors.red),
                        ),
                      ),
                    ),
                    loading: () => const Center(
                      child: PlanDetailShimmer(),
                    ),
                  ),
                ),
              ),
            ),
            bookingService.when(
              data: (data) {
                if (data.isEmpty) return const SizedBox.shrink();
                final userPackage = data.first;
                final isExpired = userPackage.expiryAt != null && 
                                userPackage.expiryAt!.isBefore(DateTime.now());
                final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
                                  (userPackage.secondaryTotal != null && 
                                   userPackage.secondaryUsed != null &&
                                   userPackage.secondaryTotal == userPackage.secondaryUsed);
                
                return (isExpired || isCompleted)
                    ? ValueListenableBuilder<bool>(
                        valueListenable: _isLoadingNotifier,
                        builder: (context, isLoading, _) {
                          return AppUtils.ContainerActionButton(
                              context: context,
                              text: "Renew now to continue saving",
                              isLoading: isLoading,
                              onPressed: () => _handleRenewPackage(userPackage));
                        }
                      )
                    : ValueListenableBuilder<bool>(
                    valueListenable: _isLoadingNotifier,
                    builder: (context, isLoading, _) {
                      return AppUtils.ContainerActionButton(
                          context: context,
                          text: "Book now",
                          isLoading: isLoading,
                          onPressed: () => _handleBookNow(userPackage));
                    }
                );
              },
              error: (_, __) => const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBookNow(UserPackage userPackage) async {
    if (_isLoadingNotifier.value) return;
    _isLoadingNotifier.value = true;
    
    final packageType = userPackage.package?.packageType;
    final optionId = userPackage.selectedServiceOptionId;
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    try {
      if (packageType == 'LINKED_TO_SERVICE' || packageType == 'DIRECT') {
        final result = await ref
            .watch(taskRepositoryProvider)
            .fetchServiceById(userPackage.package!.serviceId!);

        result.fold((error) {
          _isLoadingNotifier.value = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${error.message}')),
          );
        }, (service) async {
          // Check if service has addons
          final hasAddons = !(await ref.read(taskServiceProvider).shouldSkipAddOnsStep(service));
          
          if (hasAddons) {
            // Show AddTaskModelSheet first
            List<AddOnModel>? addons;
            if (kIsWeb) {
              addons = await showDialog<List<AddOnModel>>(
                context: context,
                builder: (context) => CommonWebModalSheet(
                  child: IntrinsicWidth(
                    child: IntrinsicHeight(
                      child: AddTaskModelSheet(
                        service: service,
                        isYourTaskList: false,
                        categoryId: userPackage.package!.categoryIds?.isNotEmpty == true ? 
                                  userPackage.package!.categoryIds!.first : 1,
                        packageId: userPackage.package!.id,
                        packageBookingId: userPackage.id,
                        isPackageServiceBooking: true,
                        optionId: optionId,
                      ),
                    ),
                  ),
                ),
              );
            } else {
              addons = await showModalBottomSheet<List<AddOnModel>>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => AddTaskModelSheet(
                  service: service,
                  isYourTaskList: false,
                  categoryId: userPackage.package!.categoryIds?.isNotEmpty == true ? 
                            userPackage.package!.categoryIds!.first : 1,
                  packageId: userPackage.package!.id,
                  packageBookingId: userPackage.id,
                  isPackageServiceBooking: true,
                  optionId: optionId,
                ),
              );
            }

            if (addons != null) {
              // Regular service booking from a package
              await ref.read(taskServiceProvider).updatePriceBreakdown(
                serviceId: service.id.toString(),
                optionId: optionId,
                isFromPackage: false,
                packageId: userPackage.package!.id,
                isPackageServiceBooking: true,
              );

              if (mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CartPage(
                      optionId: optionId,
                      service: service,
                      selectedAddons: addons,
                      canEditAddons: true,
                      packageId: userPackage.package!.id ?? (true ? service.id : null),
                      isFromPackage: false,
                      categoryId: userPackage.package!.categoryIds?.isNotEmpty == true ? 
                                userPackage.package!.categoryIds!.first : 1,
                      packageBookingId: userPackage.id,
                      isPackageServiceBooking: true,
                    ),
                  ),
                );
              }
            }
          } else {
            // No addons, proceed with normal flow
            await ref.read(taskServiceProvider).updatePriceBreakdown(
              serviceId: service.id.toString(),
              optionId: optionId,
              isFromPackage: false,
              packageId: userPackage.package!.id,
              isPackageServiceBooking: true,
            );

            if (mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartPage(
                    optionId: optionId,
                    service: service,
                    selectedAddons: [],
                    canEditAddons: false,
                    packageId: userPackage.package!.id ?? (true ? service.id : null),
                    isFromPackage: false,
                    categoryId: userPackage.package!.categoryIds?.isNotEmpty == true ? 
                              userPackage.package!.categoryIds!.first : 1,
                    packageBookingId: userPackage.id,
                    isPackageServiceBooking: true,
                  ),
                ),
              );
            }
          }
          
          _isLoadingNotifier.value = false;
        });
      } else {
        // For multi-service packages
        if (isDesktopView) {
          showDialog(
            context: context,
            builder: (context) => SelectCategorySheet(
              categoriesId: userPackage.package!.categoryIds!,
              packageBookingId: userPackage.id ?? 0,
              packageId: userPackage.package?.id ?? 0,
            ),
          );
        } else {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return SelectCategorySheet(
                categoriesId: userPackage.package!.categoryIds!,
                packageBookingId: userPackage.id ?? 0,
                packageId: userPackage.package?.id ?? 0,
              );
            },
          );
        }
        _isLoadingNotifier.value = false;
      }
    } catch (e) {
      _isLoadingNotifier.value = false;
      print('Error in _handleBookNow: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error booking service: $e')),
      );
    }
  }
}
