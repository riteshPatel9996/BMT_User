import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details_web.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/rating_section_widget.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/select_category_service_sheet.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../cart/cart_screen.dart';
import '../../cart/providers/cart_notifier.dart';
import '../../cart/repository/cart_repository.dart';
import '../../cart/providers/fetch_cart_provider.dart';
import '../model/rating_model.dart';

class PlanBookingCard extends ConsumerStatefulWidget {
  const PlanBookingCard({required this.planBooking, super.key});
  final UserPackage planBooking;

  @override
  ConsumerState<PlanBookingCard> createState() => _PlanBookingCardState();
}

class _PlanBookingCardState extends ConsumerState<PlanBookingCard> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final double displayRating =
        (widget.planBooking.ratings?.rating ?? 0).toDouble();

    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHeader(isDesktopView),
          verticalSpaceRegular,
          const Divider(height: 0, color: Color(0xffCACACA)),
          verticalSpaceRegular,
          _buildPlanDetails(isDesktopView, displayRating),
        ]));
  }

  Widget _buildHeader(bool isDesktopView) {
    if (isDesktopView) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Text(
            'Booking #${widget.planBooking.id}',
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          horizontalSpaceRegular,
          Text(
            "| ${AppUtils.simpleFormatDate(widget.planBooking.createdAt)}",
            style: appTextTheme.labelMedium?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          const Spacer(),
          Text(
            '₹${widget.planBooking.pricingBreakdown?.total}',
            style: appTextTheme.labelMedium
                ?.copyWith(color: const Color(0XFF6A6A6A)),
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Booking #${widget.planBooking.id}',
                style: appTextTheme.bodyMedium?.copyWith(
                  color: AppColors.primary,
                ),
              ),
              Text(
                AppUtils.simpleFormatDate(widget.planBooking.createdAt),
                style: appTextTheme.labelMedium?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
          verticalSpaceRegular,
          Text(
            '₹${widget.planBooking.pricingBreakdown?.total}',
            style: appTextTheme.headlineSmall
                ?.copyWith(color: const Color(0XFF6A6A6A)),
          ),
        ],
      );
    }
  }

  Widget _buildPlanDetails(bool isDesktopView, double displayRating) {
    final expiryDate = widget.planBooking.expiryAt;
    final isExpired = expiryDate != null && expiryDate.isBefore(DateTime.now());
    final isCompleted =
        (widget.planBooking.primaryTotal == widget.planBooking.primaryUsed) ||
            (widget.planBooking.secondaryTotal != null &&
                widget.planBooking.secondaryUsed != null &&
                widget.planBooking.secondaryTotal ==
                    widget.planBooking.secondaryUsed);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.planBooking.package?.name ?? 'Package',
          style: appTextTheme.bodyMedium?.copyWith(
            color: AppColors.primary,
          ),
        ),
        isDesktopView ? verticalSpaceTiny : verticalSpaceRegular,
        _buildCategoryAndValidity(isDesktopView, isExpired, isCompleted),
        verticalSpaceRegular,
        if (!isExpired && !isCompleted) ...[
          ProgressIndicatorBar(
            isDesktop: isDesktopView,
            primaryTotal: widget.planBooking.primaryTotal!,
            primaryUnit: widget.planBooking.primaryUnit!,
            primaryUsed: widget.planBooking.primaryUsed!,
            secondaryTotal: widget.planBooking.secondaryTotal,
            secondaryUnit: widget.planBooking.secondaryUnit,
            secondaryUsed: widget.planBooking.secondaryUsed,
            date: widget.planBooking.expiryAt ?? DateTime.now(),
          ),
          verticalSpaceRegular,
        ],
        if (!isDesktopView && isCompleted) ...[
          const Divider(height: 0, color: Color(0xffCACACA)),
          _buildRatingSection(displayRating, false),
        ],
        const Divider(height: 0, color: Color(0xffCACACA)),
        verticalSpaceRegular,
        isDesktopView
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  isCompleted
                      ? _buildRatingSection(displayRating, true)
                      : const SizedBox.shrink(),
                  _buildActionButtons(isDesktopView, isExpired, isCompleted)
                ],
              )
            : _buildActionButtons(false, isExpired, isCompleted)
      ],
    );
  }

  Widget _buildCategoryAndValidity(
      bool isDesktopView, bool isExpired, bool isCompleted) {
    final expiryDate = widget.planBooking.expiryAt;

    if (isDesktopView) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.planBooking.package?.servingCategories?.map((cat) => cat.name).where((name) => name != null).join(' / ') ?? '',
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          if (isExpired || isCompleted) ...[
            Text(
              "You saved ₹xxxx with this package!",
              style: appTextTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
          Text(
            isExpired
                ? "Expired on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                : isCompleted
                    ? "Completed on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                    : "Valid until ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
            style: appTextTheme.headlineSmall?.copyWith(
              fontSize: 16,
              color: isCompleted
                  ? Colors.green
                  : isExpired
                      ? Colors.red
                      : const Color(0xFF6A6A6A),
            ),
          ),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.planBooking.package?.servingCategories?.map((cat) => cat.name).where((name) => name != null).join(' / ') ?? '',
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          verticalSpaceRegular,
          if (isExpired || isCompleted) ...[
            Text(
              "You saved ₹xxxx with this package!",
              style: appTextTheme.bodyMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
          if (expiryDate != null) ...[
            verticalSpaceTiny,
            Text(
              isExpired
                  ? "Expired on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                  : isCompleted
                      ? "Completed on ${AppUtils.simpleFormatDateWithYear(expiryDate)}"
                      : "Valid until ${AppUtils.simpleFormatDateWithYear(expiryDate)}",
              style: appTextTheme.headlineSmall?.copyWith(
                color: isCompleted
                    ? Colors.green
                    : isExpired
                        ? Colors.red
                        : const Color(0xFF6A6A6A),
              ),
            ),
          ],
        ],
      );
    }
  }

  Widget _buildRatingSection(double displayRating, bool isDesktop) {
    return RatingSectionWidget(
      bookingId: widget.planBooking.id ?? 0,
      displayRating: displayRating,
      ratingModel: widget.planBooking.ratings ?? RatingModel(),
      isPackage: true,
      isDeskTop: isDesktop,
    );
  }

  Widget _buildActionButtons(bool isDesktop, bool isExpired, bool isCompleted) {
    return Row(
      children: [
        OutlinedButton(
          onPressed: () {
            if (isDesktop) {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => PlanDetailsWebPage(
                            userPackage: widget.planBooking,
                          )));
            } else {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => PlanDetailsPage(
                            packageBookingId: widget.planBooking.id ?? 0,
                          )));
            }
          },
          style: ElevatedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            padding: EdgeInsets.symmetric(
                vertical: isDesktop ? 18 : 16.0, horizontal: 16),
          ),
          child: Text(
            'Plan details',
            style: appTextTheme.headlineSmall?.copyWith(
                fontSize: isDesktop ? 18 : 14, color: AppColors.primary),
          ),
        ),
        horizontalSpaceRegular,
        Container(
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: ValueListenableBuilder<bool>(
              valueListenable: _isLoadingNotifier,
              builder: (context, isLoading, _) {
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: EdgeInsets.symmetric(
                        vertical: isDesktop ? 18 : 16.0, horizontal: 16),
                  ),
                  onPressed: (isLoading)
                      ? null
                      : () => _handleBookAgain(isExpired || isCompleted),
                  child: isLoading
                      ? const SizedBox(
                          height: 15,
                          width: 15,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 1,
                          ),
                        )
                      : Text(
                          (isExpired || isCompleted)
                              ? "Renew"
                              : (widget.planBooking.primaryUsed ?? 0) == 0
                                  ? "Book now"
                                  : 'Book again',
                          style: appTextTheme.headlineSmall?.copyWith(
                            fontSize: isDesktop ? 18 : 14,
                            color: Colors.white,
                          ),
                        ),
                );
              }),
        ),
      ],
    );
  }

  Future<void> _handleBookAgain([bool isRenew = false]) async {
    _isLoadingNotifier.value = true;

    final packageType = widget.planBooking.package?.packageType;
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    try {
      if (packageType == 'LINKED_TO_SERVICE' || packageType == 'DIRECT') {
        if (!isRenew) {
          await ref.read(cartNotifierProvider.notifier).addPackageServiceToCart(
            context: context,
            packageBookingId: widget.planBooking.id ?? 0,
            packageServiceId: null,
            packageId: widget.planBooking.package?.id,
            selectedServiceOptionId: null,
            addons: null,
            navigateToCart: true,
          );
          _isLoadingNotifier.value = false;
        } else {
          // Renew: duplicate package booking, invalidate cart and navigate
          await ref.read(cartRepositoryProvider).duplicatePackageBooking(
                packageBookingId: widget.planBooking.id!,
              );
          ref.invalidate(fetchCartProvider);
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CartScreenPage(),
              ),
            );
          }
          _isLoadingNotifier.value = false;
        }
      } else {
        // For multi-category packages (MULTI_CATEGORY)
        if (isRenew) {
          // Renew: duplicate package booking, invalidate cart and navigate
          await ref.read(cartRepositoryProvider).duplicatePackageBooking(
                packageBookingId: widget.planBooking.id!,
              );
          ref.invalidate(fetchCartProvider);
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CartScreenPage(),
              ),
            );
          }
          _isLoadingNotifier.value = false;
        } else {
          // Regular service selection from package
          if (isDesktopView) {
            showDialog(
              context: context,
              builder: (context) => SelectCategorySheet(
                servingCategories: widget.planBooking.package!.servingCategories ?? [],
                packageBookingId: widget.planBooking.id ?? 0,
                packageId: widget.planBooking.package?.id ?? 0,
              ),
            );
          } else {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) {
                return SelectCategorySheet(
                  servingCategories: widget.planBooking.package!.servingCategories ?? [],
                  packageBookingId: widget.planBooking.id ?? 0,
                  packageId: widget.planBooking.package?.id ?? 0,
                );
              },
            );
          }
          _isLoadingNotifier.value = false;
        }
      }
    } catch (e) {
      _isLoadingNotifier.value = false;
      print('Error in _handleBookAgain: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
