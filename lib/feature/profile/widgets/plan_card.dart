import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../widgets/rating_modal_sheet.dart';

class PlanCard extends StatefulWidget {
  final String planType;
  final String services;
  final VoidCallback onPlanDetails;
  final VoidCallback onAction;
  final bool isExpired;
  final bool isBookNow;
  final int length;
  final int deliverLength;

  const PlanCard({
    super.key,
    required this.planType,
    required this.services,
    required this.onPlanDetails,
    required this.onAction,
    required this.length,
    required this.deliverLength,
    this.isExpired = false,
    this.isBookNow = false,
  });

  @override
  State<PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<PlanCard> {
  int _currentRating = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isBookNow ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Booking #21938',
                style: appTextTheme.bodyMedium?.copyWith(
                  color: widget.isBookNow ? Colors.white : AppColors.primary,
                ),
              ),
              Text(
                "23 Jun",
                style: appTextTheme.labelMedium?.copyWith(
                  color:
                      widget.isBookNow ? Colors.white : const Color(0xFF6A6A6A),
                ),
              ),
            ],
          ),
          verticalSpaceSmall,
          Text(
            '₹1100',
            style: appTextTheme.headlineSmall?.copyWith(
                color: widget.isBookNow ? Colors.white : Color(0XFF6A6A6A)),
          ),
          verticalSpaceSmall,
          Divider(
              height: 0,
              color: widget.isBookNow ? Colors.white : Color(0xffCACACA)),
          verticalSpaceSmall,
          widget.isBookNow
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SvgPicture.asset(SvgPaths.bookMyTaskClubGroupIcon),
                    verticalSpaceRegular,
                    Text(
                      "Valid until 04 Jan 2024",
                      style: appTextTheme.displaySmall?.copyWith(
                        color: Colors.white,
                      ),
                    )
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.planType,
                      style: appTextTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    verticalSpaceSmall,
                    Text(
                      widget.services,
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: const Color(0xFF6A6A6A),
                      ),
                    ),
                    verticalSpaceRegular,
                    // Progress indicator line
                    widget.isExpired
                        ? Text(
                            "You saved ₹20439 with this package!",
                            style: appTextTheme.bodyMedium
                                ?.copyWith(color: AppColors.primary),
                          )
                        : Row(
                            children: List.generate(
                              widget.length,
                              (index) => Flexible(
                                child: Container(
                                  height: 4,
                                  margin: EdgeInsets.only(
                                      right:
                                          index == widget.length - 1 ? 0 : 4),
                                  decoration: BoxDecoration(
                                    color: index < widget.deliverLength
                                        ? AppColors.primary
                                        : const Color(0xFFDFC9E4),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ),
                          ),
                    verticalSpaceRegular,
                    widget.isExpired
                        ? Text(
                            "Expired on 22 Jun 2024",
                            style: appTextTheme.displaySmall
                                ?.copyWith(color: const Color(0xffD70015)),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  "You’ve used 2 hours of service",
                                  style: appTextTheme.displaySmall?.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              Flexible(
                                child: Text(
                                  "Valid until 04 Jan 2024",
                                  style: appTextTheme.displaySmall?.copyWith(
                                    color: const Color(0xFF6A6A6A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
          verticalSpaceRegular,
          const Divider(
              height: 0,
              color: Color(0xffCACACA)),
          verticalSpaceRegular,
          InkWell(
            onTap: () {
              RatingModalSheet.show(context);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Rate your experience',
                  style: appTextTheme.titleSmall?.copyWith(
                      color:
                          widget.isBookNow ? Colors.white : AppColors.primary),
                ),
                Row(
                  children: List.generate(
                    5,
                    (index) => InkWell(
                      onTap: () {
                        setState(() {
                          _currentRating = index + 1;
                        });
                      },
                      child: Icon(
                          index < _currentRating
                              ? Icons.star
                              : Icons.star_border,
                          size: 20,
                          color: widget.isBookNow
                              ? Colors.white
                              : AppColors.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          verticalSpaceRegular,
          const Divider(
              height: 0,
              color: Color(0xffCACACA)),
          verticalSpaceRegular,
          Row(
            children: [
              OutlinedButton(
                onPressed: widget.onPlanDetails,
                style: ElevatedButton.styleFrom(
                  side: BorderSide(
                      color:
                          widget.isBookNow ? Colors.white : AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                      vertical: 16.0, horizontal: 16),
                ),
                child: Text(
                  widget.isBookNow ? "Explore benefits" : 'Plan details',
                  style: appTextTheme.headlineSmall?.copyWith(
                      color:
                          widget.isBookNow ? Colors.white : AppColors.primary),
                ),
              ),
              horizontalSpaceRegular,
              widget.isExpired
                  ? OutlinedButton(
                      onPressed: widget.onPlanDetails,
                      style: ElevatedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16.0, horizontal: 16),
                      ),
                      child: Text(
                        "Renew now",
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: Colors.red,
                        ),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        gradient: widget.isBookNow
                            ? const LinearGradient(
                                colors: [Color(0xffFFEA75), Color(0xffBD7611)],
                              )
                            : const LinearGradient(
                                colors: [AppColors.primary, AppColors.primary],
                              ),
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
                          padding: const EdgeInsets.symmetric(
                              vertical: 16.0, horizontal: 16),
                        ),
                        onPressed: widget.onAction,
                        child: Text(widget.isBookNow ?"Book now":
                          'Book again',
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: widget.isBookNow
                                ? AppColors.primary
                                : Colors.white,
                          ),
                        ),
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
