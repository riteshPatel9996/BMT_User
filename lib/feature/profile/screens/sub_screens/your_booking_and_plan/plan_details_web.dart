import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/screens/cart_screen.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/profile/shimmer/plan_detail_shimmer.dart';
import 'package:bookmytask/feature/service/screens/web_service_booking_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../task/models/user_package.dart';
import '../../../widgets/booking_card.dart';
import '../../../widgets/contact_details_widget.dart';

@RoutePage()
class PlanDetailsWebPage extends ConsumerStatefulWidget {
  const PlanDetailsWebPage({
    super.key,
    required this.userPackage,
  });
  final UserPackage userPackage;

  @override
  ConsumerState<PlanDetailsWebPage> createState() => _PlanDetailsWebPageState();
}

class _PlanDetailsWebPageState extends ConsumerState<PlanDetailsWebPage> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  Future<void> _refreshBookings() async {
    // First refresh the package booking details if we have packageBookingId
    if (widget.userPackage.id != null) {
      try {
        // Refresh package booking details
        ref.invalidate(
            fetchPackageBookingDetailProvider(widget.userPackage.id!));

        // Refresh service bookings
        ref.invalidate(
            fetchAllServiceBookingProfileProvider(widget.userPackage.id!));
      } catch (e) {
        // Fallback to original refresh if the new one fails
        ref.invalidate(fetchAllServiceBookingProfileProvider(
            widget.userPackage.id ?? widget.userPackage.packageId));
      }
    }
  }

  Future<void> _handleRenewPackage() async {
    if (_isLoadingNotifier.value) return;
    _isLoadingNotifier.value = true;

    try {
      final userPackage = widget.userPackage;
      final packageType = userPackage.package?.packageType;
      final optionId = userPackage.selectedServiceOptionId;

      if (packageType == 'LINKED_TO_SERVICE' || packageType == 'DIRECT') {
        // For linked or direct packages, fetch the associated service
        final result = await ref
            .read(taskRepositoryProvider)
            .fetchServiceById(userPackage.package!.serviceId!);

        result.fold((error) {
          _isLoadingNotifier.value = false;
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error: ${error.message}')),
            );
          }
        }, (service) async {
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
                builder: (context) => WebCartPage(
                  isLoading: false,
                  service: service,
                  categoryId:
                      userPackage.package!.categoryIds?.isNotEmpty == true
                          ? userPackage.package!.categoryIds!.first
                          : 1,
                  isFromPackage: true, // Important: This is a package booking
                  optionId: optionId,
                  packageId: userPackage.package!.id,
                  canEditAddons: false,
                  packageBookingId: null,
                  isPackageServiceBooking:
                      false, // No parent package booking for renewal
                ),
              ),
            );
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
              builder: (context) => WebCartPage(
                isLoading: false,
                service: service,
                categoryId: userPackage.package!.categoryIds?.isNotEmpty == true
                    ? userPackage.package!.categoryIds!.first
                    : 1,
                isFromPackage: true,
                optionId: null,
                packageId: userPackage.package!.id,
                canEditAddons:
                    false, // Don't allow editing addons for package renewal
                packageBookingId: null, isPackageServiceBooking: false,
              ),
            ),
          );
        }
        _isLoadingNotifier.value = false;
      }
    } catch (e) {
      _isLoadingNotifier.value = false;
      debugPrint('Error in _handleRenewPackage: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error renewing package: $e')),
        );
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userPackage = widget.userPackage;
    final bookingService =
        ref.watch(fetchAllServiceBookingProfileProvider(widget.userPackage.id));
    // Responsive breakpoints
    final isSmallScreen = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshBookings,
                    color: AppColors.primary,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isSmallScreen ? 16 : 121.0,
                          vertical: 24,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Section
                            _buildHeaderSection(),
                            verticalSpaceMedium,

                            // Main Content with Responsive Layout
                            if (isSmallScreen)
                              // Mobile Layout - Single Column
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildLeftSection(userPackage, isSmallScreen),
                                  const SizedBox(height: 24),
                                  _buildRightSection(bookingService),
                                ],
                              )
                            else
                              // Desktop Layout - Two Columns
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: SingleChildScrollView(
                                      child: _buildLeftSection(
                                          userPackage, isSmallScreen),
                                    ),
                                  ),
                                  const SizedBox(width: 50),
                                  Expanded(
                                    flex: 3,
                                    child: SingleChildScrollView(
                                      child: _buildRightSection(bookingService),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Bottom Action Button - only for mobile when needed
                if (isSmallScreen && _shouldShowRenewButton())
                  ValueListenableBuilder<bool>(
                    valueListenable: _isLoadingNotifier,
                    builder: (context, isLoading, _) {
                      return AppUtils.ContainerActionButton(
                        context: context,
                        text: "Renew now to continue saving",
                        isLoading: isLoading,
                        onPressed: _handleRenewPackage,
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    final userPackage = widget.userPackage;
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

    return Row(
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          child: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
          ),
        ),
        Text(
          "Booking #${widget.userPackage.id}",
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
    );
  }

  Widget _buildLeftSection(UserPackage userPackage, bool isSmallScreen) {
    final expiryDate = userPackage.expiryAt;
    final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
    final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
        (userPackage.secondaryTotal != null &&
            userPackage.secondaryUsed != null &&
            userPackage.secondaryTotal == userPackage.secondaryUsed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Package Details
        Text(
          userPackage.package?.name ?? "Quarterly maintenance package",
          style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
        ),
        verticalSpaceRegular,
        Text(
          userPackage.package?.categoryNames?.join(' / ') ?? '',
          style: appTextTheme.displaySmall
              ?.copyWith(color: const Color(0xff6A6A6A)),
        ),
        verticalSpaceMedium,

        // Progress Container with status-based styling
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          decoration: BoxDecoration(
            color:
                isExpired ? const Color(0xffFF9800) : const Color(0XFFF2F2F2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (!isExpired) ...[
                    Text(
                      "₹${userPackage.pricingBreakdown?.total ?? 0}",
                      style: appTextTheme.headlineSmall
                          ?.copyWith(color: const Color(0xff6A6A6A)),
                    ),
                  ],
                  if (isExpired) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Expired on ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
                          style: appTextTheme.headlineSmall
                              ?.copyWith(color: Colors.red),
                        ),
                        verticalSpaceRegular,
                        Text("You saved ₹xxxx with this package!",
                            style: appTextTheme.bodyMedium
                                ?.copyWith(color: Colors.white)),
                      ],
                    ),
                  ] else ...[
                    Text(
                      isCompleted
                          ? "Completed on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                          : "Valid until ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
                      style: appTextTheme.headlineSmall?.copyWith(
                          color: isCompleted
                              ? Colors.green
                              : const Color(0xff6A6A6A)),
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
                  date: userPackage.expiryAt ?? DateTime.now(),
                ),
              ],
            ],
          ),
        ),
        verticalSpaceMedium,
        const ClubCard(),
        verticalSpaceLarge,
        if (!isSmallScreen && (isExpired || isCompleted))
          ValueListenableBuilder<bool>(
            valueListenable: _isLoadingNotifier,
            builder: (context, isLoading, _) {
              return ElevatedButton(
                onPressed: isLoading ? null : _handleRenewPackage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                ),
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        "Renew now to continue saving",
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              );
            },
          ),
      ],
    );
  }

  bool _shouldShowRenewButton() {
    final userPackage = widget.userPackage;
    final expiryDate = userPackage.expiryAt;
    final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
    final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
        (userPackage.secondaryTotal != null &&
            userPackage.secondaryUsed != null &&
            userPackage.secondaryTotal == userPackage.secondaryUsed);

    return isExpired || isCompleted;
  }

  Widget _buildRightSection(AsyncValue bookingService) {
    final userPackage = widget.userPackage;
    final expiryDate = userPackage.expiryAt;
    final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
    final isCompleted = (userPackage.primaryTotal == userPackage.primaryUsed) ||
        (userPackage.secondaryTotal != null &&
            userPackage.secondaryUsed != null &&
            userPackage.secondaryTotal == userPackage.secondaryUsed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Booked Services",
          style: appTextTheme.titleMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        verticalSpaceMedium,
        bookingService.when(
          data: (data) {
            if (data.isEmpty) {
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
              itemCount: data.length,
              itemBuilder: (context, index) {
                final booking = data[index];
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
          error: (er, st) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Error loading service bookings: ${er.toString()}',
                style: appTextTheme.labelMedium?.copyWith(color: Colors.red),
              ),
            ),
          ),
          loading: () => const PlanDetailShimmer(),
        ),
      ],
    );
  }
}
