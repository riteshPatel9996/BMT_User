import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/shimmer_base.dart';
import 'package:bookmytask/feature/service/web_widgets/bmt_assurance.dart';
import 'package:bookmytask/feature/service/web_widgets/club_category_card.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/paths.dart';

class ServiceWebHighlightPromotions extends StatelessWidget {
  const ServiceWebHighlightPromotions(
      {super.key,
      required this.categoryName,
      required this.isComeFromDiscountedServices,
      this.isComeFromHappyHourServices = false,
      this.categoryImage});
  final String categoryName;
  final bool isComeFromDiscountedServices;
  final bool isComeFromHappyHourServices;
  final String? categoryImage;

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
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: categoryImage ??
                  'https://cdn.pixabay.com/photo/2015/11/06/15/14/service-1028805_640.jpg',
              height: 307,
              width: double.infinity,
              fit: BoxFit.contain,
              placeholder: (context, url) => ShimmerBase(
                child: Container(
                  color: AppColors.thirdColor,
                  height: 307,
                  width: double.infinity,
                ),
              ),
              errorWidget: (context, url, error) => Image.asset(AppPaths.carPersonIcon,
                fit: BoxFit.contain,
                height: 307,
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
