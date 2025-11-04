import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';

import 'package:bookmytask/feature/profile/shimmer/plan_detail_shimmer.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/profile/service/profile_task_service.dart';

import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../../../../task/models/user_package.dart';

import '../../../../task/providers/fetch_booking_confirmed.dart';
import '../../../provider/get_user_service_bookings_provider.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/contact_details_widget.dart';
import '../../../model/user_services_booking_detail.dart';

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
    ref.invalidate(getPackageBookingDetailsProvider(widget.packageBookingId));
    ref.invalidate(packageServiceBookingsProvider(widget.packageBookingId));
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  Future<void> _handleRenewPackage(UserPackage userPackage) async {
    await ref.read(profileTaskServiceProvider).handleRenewPackage(
      userPackage: userPackage,
      context: context,
      isLoadingNotifier: _isLoadingNotifier,
    );
  }

  Future<void> _handleBookNow(UserPackage userPackage) async {
    await ref.read(profileTaskServiceProvider).handleBookNow(
      userPackage: userPackage,
      context: context,
      isLoadingNotifier: _isLoadingNotifier,
    );
  }

  @override
  Widget build(BuildContext context) {
    final packageDetailsAsync =
        ref.watch(getPackageBookingDetailsProvider(widget.packageBookingId));
    final packageServiceBooking = ref.watch(packageServiceBookingsProvider(widget.packageBookingId));
    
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
                  packageDetailsAsync.when(
                    data: (packageDetails) {
                      
                      if (packageDetails.packageBooking == null) {
                        return const Center(
                          child: Text('No package booking details found.'),
                        );
                      }
                      
                      // Create a UserPackage object from the parsed data
                      final userPackage = UserPackage(
                        id: packageDetails.packageBooking?.id,
                        createdAt: packageDetails.packageBooking?.createdAt,
                        updatedAt: packageDetails.packageBooking?.updatedAt,
                        userId: packageDetails.packageBooking?.userId,
                        packageId: packageDetails.packageBooking?.packageId,
                        primaryTotal: packageDetails.packageBooking?.primaryTotal,
                        primaryUsed: packageDetails.packageBooking?.primaryUsed,
                        primaryUnit: packageDetails.packageBooking?.primaryUnit,
                        secondaryTotal: packageDetails.packageBooking?.secondaryTotal,
                        secondaryUsed: packageDetails.packageBooking?.secondaryUsed,
                        secondaryUnit: packageDetails.packageBooking?.secondaryUnit,
                        isActive: packageDetails.packageBooking?.isActive,
                        selectedServiceOptionId: packageDetails.packageBooking?.selectedServiceOptionId,
                        razorpayOrderId: packageDetails.packageBooking?.razorpayOrderId,
                        razorpayPaymentId: packageDetails.packageBooking?.razorpayPaymentId,
                        status: packageDetails.packageBooking?.status,
                        intendedWalletDeduction: packageDetails.packageBooking?.intendedWalletDeduction,
                        categoryId: packageDetails.packageBooking?.categoryId,
                        planId: packageDetails.packageBooking?.planId,
                        expiryAt: packageDetails.expiryOn,
                        pricingBreakdown: packageDetails.pricingBreakdown,
                        package: packageDetails.package != null ? Package(
                          id: packageDetails.package?.id,
                          name: packageDetails.package?.name,
                          description: packageDetails.package?.description,
                          packageType: packageDetails.package?.packageType,
                          servingCategories: packageDetails.package?.servingCategories?.map((cat) => 
                            ServingCategory(
                              id: cat.id,
                              name: cat.name,
                              description: cat.description,
                            )
                          ).toList(),
                        ) : null,
                      );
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
                              userPackage.package?.servingCategories?.map((cat) => cat.name).where((name) => name != null).join(' / ') ?? '',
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
                      packageServiceBooking.when(
                              data: (services) {

                                if (services.isEmpty) {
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
                                  itemCount: services.length,
                                  itemBuilder: (context, index) {
                                    final booking = services[index];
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
                              loading: () => const PlanDetailShimmer(),
                              error: (error, stackTrace) {
                                return Center(
                                  child: Text(
                                    'Error loading service bookings: ${error.toString()}',
                                    style: appTextTheme.labelMedium
                                        ?.copyWith(color: AppColors.primary),
                                  ),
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
            packageDetailsAsync.when(
              data: (packageDetails) {
                if (packageDetails.packageBooking == null) return const SizedBox.shrink();
                
                final userPackage = UserPackage(
                  id: packageDetails.packageBooking?.id,
                  createdAt: packageDetails.packageBooking?.createdAt,
                  updatedAt: packageDetails.packageBooking?.updatedAt,
                  userId: packageDetails.packageBooking?.userId,
                  packageId: packageDetails.packageBooking?.packageId,
                  primaryTotal: packageDetails.packageBooking?.primaryTotal,
                  primaryUsed: packageDetails.packageBooking?.primaryUsed,
                  primaryUnit: packageDetails.packageBooking?.primaryUnit,
                  secondaryTotal: packageDetails.packageBooking?.secondaryTotal,
                  secondaryUsed: packageDetails.packageBooking?.secondaryUsed,
                  secondaryUnit: packageDetails.packageBooking?.secondaryUnit,
                  isActive: packageDetails.packageBooking?.isActive,
                  selectedServiceOptionId: packageDetails.packageBooking?.selectedServiceOptionId,
                  razorpayOrderId: packageDetails.packageBooking?.razorpayOrderId,
                  razorpayPaymentId: packageDetails.packageBooking?.razorpayPaymentId,
                  status: packageDetails.packageBooking?.status,
                  intendedWalletDeduction: packageDetails.packageBooking?.intendedWalletDeduction,
                  categoryId: packageDetails.packageBooking?.categoryId,
                  planId: packageDetails.packageBooking?.planId,
                  expiryAt: packageDetails.expiryOn,
                  pricingBreakdown: packageDetails.pricingBreakdown,
                  package: packageDetails.package != null ? Package(
                    id: packageDetails.package?.id,
                    name: packageDetails.package?.name,
                    description: packageDetails.package?.description,
                    packageType: packageDetails.package?.packageType,
                    servingCategories: packageDetails.package?.servingCategories?.map((cat) => 
                      ServingCategory(
                        id: cat.id,
                        name: cat.name,
                        description: cat.description,
                      )
                    ).toList(),
                  ) : null,
                );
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
                          text: (userPackage.primaryUsed ?? 0) == 0
                              ? "Book now"
                              : "Book again",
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
}
