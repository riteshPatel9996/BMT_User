import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/your_booking_and_plan/plan_details.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/progress_bar_indicator.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/rating_section_widget.dart';
import 'package:bookmytask/feature/profile/widgets/sub_widgets/select_category_service_sheet.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../model/rating_model.dart';

class PlanBookingCard extends ConsumerStatefulWidget {
  const PlanBookingCard({required this.planBooking, super.key});
  final UserPackage planBooking;

  @override
  ConsumerState<PlanBookingCard> createState() => _PlanBookingCardState();
}

class _PlanBookingCardState extends ConsumerState<PlanBookingCard> {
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
        _buildCategoryAndValidity(isDesktopView),
        verticalSpaceRegular,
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
        if (!isDesktopView) ...[
          const Divider(height: 0, color: Color(0xffCACACA)),
          _buildRatingSection(displayRating, false),
        ],
        const Divider(height: 0, color: Color(0xffCACACA)),
        verticalSpaceRegular,
        isDesktopView
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildRatingSection(displayRating, true),
                  _buildActionButtons(isDesktopView)
                ],
              )
            : _buildActionButtons(false)
      ],
    );
  }

  Widget _buildCategoryAndValidity(bool isDesktopView) {
    if (isDesktopView) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.planBooking.package?.categoryNames?.join(' / ') ?? '',
            style: appTextTheme.headlineSmall?.copyWith(
              fontSize: 16,
              color: const Color(0xFF6A6A6A),
            ),
          ),
          Text(
            "Valid until ${AppUtils.simpleFormatDateWithYear(widget.planBooking.expiryAt)}",
            style: appTextTheme.headlineSmall?.copyWith(
              fontSize: 16,
              color: const Color(0xFF6A6A6A),
            ),
          ),
        ],
      );
    } else {
      return Text(
        widget.planBooking.package?.categoryNames?.join(' / ') ?? '',
        style: appTextTheme.headlineSmall?.copyWith(
          color: const Color(0xFF6A6A6A),
        ),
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

  Widget _buildActionButtons(bool isDesktop) {
    return Row(
      children: [
        OutlinedButton(
          onPressed: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => PlanDetailsPage(
                          userPackage: widget.planBooking,
                        )));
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
          child: ElevatedButton(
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
            onPressed: () => _handleBookAgain(),
            child: Text(
              widget.planBooking.primaryUsed ==0 ?"Book now" :'Book again',
              style: appTextTheme.headlineSmall?.copyWith(
                fontSize: isDesktop ? 18 : 14,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleBookAgain() async {
    final packageType = widget.planBooking.package?.packageType;
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    if (packageType == 'LINKED_TO_SERVICE' || packageType == 'DIRECT') {
      final result = await ref
          .watch(taskRepositoryProvider)
          .fetchServiceById(widget.planBooking.package!.serviceId!);

      result.fold((error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${error.message}')),
        );
      }, (service) {
        ref.read(taskServiceProvider).addTask(
              service,
              1, // categoryId
              context,
              ref,
              packageId: widget.planBooking.package!.id,
              packageBookingId: widget.planBooking.id,
              isPackageServiceBooking: true,
            );
      });
    } else {
      if (isDesktopView) {
        showDialog(
          context: context,
          builder: (context) => SelectCategorySheet(
            categoriesId: widget.planBooking.package!.categoryIds!,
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
              categoriesId: widget.planBooking.package!.categoryIds!,
              packageBookingId: widget.planBooking.id ?? 0,
              packageId: widget.planBooking.package?.id ?? 0,
            );
          },
        );
      }
    }
  }
}
