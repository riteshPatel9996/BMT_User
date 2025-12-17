import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/service/web_widgets/bmt_assurance.dart';
import 'package:bookmytask/feature/service/web_widgets/club_category_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceWebHighlightPromotions extends StatelessWidget {
  const ServiceWebHighlightPromotions(
      {super.key,
      required this.categoryName,
      required this.isComeFromDiscountedServices,
      this.isComeFromHappyHourServices = false});
  final String categoryName;
  final bool isComeFromDiscountedServices;
  final bool isComeFromHappyHourServices;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isComeFromDiscountedServices
                ? categoryName
                : isComeFromHappyHourServices
                    ? categoryName
                    : "$categoryName in Mumbai",
            style: appTextTheme.titleMedium?.copyWith(
              fontSize: kIsWeb ? 24 : 24.sp,
              color: AppColors.primary,
            ),
          ),
          verticalSpaceMediumLarge,
          Container(
            height: 307,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              image: const DecorationImage(
                fit: BoxFit.cover,
                image: AssetImage(AppPaths.carPersonIcon),
              ),
            ),
          ),
          verticalSpaceMedium,
          const BmTaskAssuranceCardWeb(),
          verticalSpaceMedium,
          const ClubCardCategory(),
        ],
      ),
    );
  }
}
