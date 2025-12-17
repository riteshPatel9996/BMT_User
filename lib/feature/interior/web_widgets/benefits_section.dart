import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/paths.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BenefitsSection extends StatelessWidget {
  final double maxWidth;

  const BenefitsSection({super.key, required this.maxWidth});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final isTablet = screenWidth > 600 && screenWidth <= 900;
    
    double horizontalPadding;
    if (screenWidth > 1200) {
      horizontalPadding = screenWidth * 0.12;
    } else if (screenWidth > 900) {
      horizontalPadding = screenWidth * 0.08;
    } else if (screenWidth > 600) {
      horizontalPadding = screenWidth * 0.06;
    } else {
      horizontalPadding = screenWidth * 0.04;
    }

    return Container(
      width: maxWidth,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: [
              _buildBenefitCard(
                context,
                icon: SvgPaths.locationAway,
                title: 'Designs centred around you',
                description: 'Vorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis.',
              ),
              _buildBenefitCard(
                context,
                icon: SvgPaths.checklist,
                title: 'Extensive 12 step quality check',
                description: 'Vorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis.',
              ),
              _buildBenefitCard(
                context,
                icon: SvgPaths.acute,
                title: 'On time delivery',
                description: 'Vorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis.',
              ),
              _buildBenefitCard(
                context,
                icon: SvgPaths.local_police,
                title: 'BMT Assurance',
                description: 'Vorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis.',
              ),
              _buildBenefitCard(
                context,
                icon: SvgPaths.setting,
                title: 'Exclusive discounts on maintenance',
                description: 'Vorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis.',
              ),
              _buildBenefitCard(
                context,
                icon: SvgPaths.bookTask,
                title: 'Free BMT Club Membership for a year',
                description: 'Vorem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate libero et velit interdum, ac aliquet odio mattis.',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitCard(
    BuildContext context, {
    required String title,
    required String icon,
    required String description,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final isTablet = screenWidth > 600 && screenWidth <= 900;

    double cardWidth;
    if (isMobile) {
      cardWidth = screenWidth * 0.9;
    } else if (isTablet) {
      cardWidth = (screenWidth - (screenWidth * 0.12) - 20) / 2;
    } else {
      cardWidth = (screenWidth - (screenWidth * 0.24) - 40) / 2;
    }

    return Container(
      width: cardWidth,
      padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 34),
      decoration: BoxDecoration(
        color: const Color(0xffF2F2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.secondary),
      ),
      child: Row(
        children: [
          SvgPicture.asset(icon,height:isMobile ? 30 : isTablet ? 40: 60 ,width: isMobile ? 20 : isTablet ? 40:60,color: AppColors.primary,),
          horizontalSpaceRegular,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isMobile? Text(
              title,
              style:appTextTheme.titleMedium?.copyWith(
                  fontSize: kIsWeb ? 16 : 16.sp
              )) : isTablet ?Text(
                    title,
                    style:appTextTheme.titleMedium?.copyWith(
                        fontSize: kIsWeb ? 20 : 20.sp
                    )):
                FittedBox(
                  child: Text(
                    title,
                    style: appTextTheme.titleMedium
                  ),
                ),
                verticalSpaceSmall,
                Text(
                  description,
                  style: isMobile? appTextTheme.bodySmall?.copyWith(fontSize: kIsWeb ? 14 : 14.sp, color: AppColors.secondary) : appTextTheme.bodySmall?.copyWith(color:  AppColors.secondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 