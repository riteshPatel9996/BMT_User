import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/fractional_rating_star.dart';
import 'package:bookmytask/feature/profile/model/rating_model.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/dialogs/rating_model_sheet.dart';
import 'package:bookmytask/feature/profile/widgets/rating_modal_sheet.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';

class RatingSectionWidget extends StatelessWidget {
  final double displayRating;
  final int bookingId;
  final int? packageBookingId;
  bool? isPackage;
  bool? isDeskTop;
  final RatingModel? ratingModel;

  RatingSectionWidget({
    super.key,
    required this.displayRating,
    required this.bookingId,
    this.ratingModel,
    this.isPackage,
    this.isDeskTop = false,
    this.packageBookingId,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        final isDesktopView =
            ResponsiveBreakpoints.of(context).largerThan(TABLET);
        final isMobileView =
            ResponsiveBreakpoints.of(context).smallerThan(TABLET);

        if (isDesktopView || !isMobileView) {
          if (displayRating == 0.0) {
            showDialog(
              context: context,
              builder: (context) => RatingModelSheet(
                bookingId: bookingId,
                isPackage: isPackage,
              ),
            );
          } else {
            showDialog(
              context: context,
              builder: (context) => RatingSuccessModelSheet(
                bookingId: bookingId,
                rating: ratingModel ?? RatingModel(),
                bookingId: bookingId,
              ),
            );
          }
        } else {
          if (displayRating == 0.0) {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => RatingModelSheet(
                bookingId: bookingId,
                isPackage: isPackage,
              ),
            );
          } else {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => RatingSuccessModelSheet(
                bookingId: bookingId,
                rating: ratingModel ?? RatingModel(),
                bookingId: bookingId,
              ),
            );
          }
        }
      },
      child: Column(
        children: [
          isDeskTop == true ? const SizedBox.shrink() : verticalSpaceRegular,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rate your experience',
                style: appTextTheme.titleSmall?.copyWith(
                    color: AppColors.primary,
                    fontSize: isDeskTop == true ? 18 : 14),
              ),
              horizontalSpaceSmall,
              FractionalRatingStars(
                rating: displayRating,
                starSize: isDeskTop == true ? 28 : 20,
                starColor: AppColors.primary,
              ),
            ],
          ),
          isDeskTop == true ? const SizedBox.shrink() : verticalSpaceRegular,
        ],
      ),
    );
  }
}
