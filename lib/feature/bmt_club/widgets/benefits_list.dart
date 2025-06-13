import 'package:bookmytask/core/theme/app_theme.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';

class BenefitsList extends StatelessWidget {
  const BenefitsList({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final benefits = [
          {
            'title': 'Flat 25% off on First Booking',
            'description':
                'Get 25% off on any service (up to ₹500) for your first booking as a BMT Club member',
            'icon': SvgPaths.gradientPercent,
          },
          {
            'title': '10% Cashback on Every Booking',
            'description':
                'For all future bookings, enjoy 10% cashback in your BMT Wallet (up to ₹100 per booking) after your first booking! Because who doesn’t love a little something back? 💸',
            'icon': SvgPaths.gradientRupee,
          },
          {
            'title': 'Happy Hours Access',
            'description':
                'Get ready for crazy discounts during exclusive BMT Happy Hours! Snag select services with up to 80% off! ',
            'icon': SvgPaths.gradientTimer,
          },
          {
            'title': 'Free Spare Part Runs',
            'description':
                'Need a spare part? No worries! BMT Club members enjoy 30 minutes of free spare procurement. Just tell us what you need! ',
            'icon': SvgPaths.gradientMultipleStop,
          },
          {
            'title': 'Task Insurance',
            'description':
                'Worry-free tasks! All bookings come with insurance for accidental damages up to ₹10,000. (Online bookings only) Peace of mind included! ',
            'icon': SvgPaths.gradientLocalPolice,
          },
          {
            'title': '2X Referrals',
            'description':
                'Refer a friend and get 2X benefits! Earn ₹200 in your BMT Wallet for each successful referral. ',
            'icon': SvgPaths.gradientGroupRupee,
          },
        ];

        return Column(
          children: benefits.map((benefit) {
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.yellow[700]!),
                  color: AppColors.primary),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 40.w,
                    height: 40.h,
                    alignment: Alignment.center,
                    child: SvgPicture.asset(
                      benefit['icon']!,
                      height: 32.h,
                      width: 32.w,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          benefit['title']!,
                          style: appTextTheme.titleSmall?.copyWith(
                            foreground: Paint()
                              ..shader = const LinearGradient(
                                colors: [
                                  Color(0xffFFEA75),
                                  Color(0xffFEE66C),
                                  Color(0xffFDD84E),
                                  Color(0xffF8AF3C),
                                  Color(0xffBD7611),
                                ],
                                stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                              ).createShader(
                                const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                              ),
                          ),
                        ),
                        verticalSpaceSmall,
                        Text(benefit['description']!,style: appTextTheme.displaySmall?.copyWith(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class AdditionalBenefit extends StatelessWidget {
  const AdditionalBenefit({
    required this.title,
    required this.description,
    required this.iconPath,
    super.key,
  });
  
  final String title;
  final String description;
  final String iconPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(
        minHeight: 180, // Ensures all boxes have same minimum height
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.yellow[700]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: SvgPicture.asset(
              iconPath,
              height: 32,
              color: Colors.yellow[700],
            ),
          ),
          verticalSpaceSemiLarge,
          Text(
            title,
            style: appTextTheme.titleSmall?.copyWith(
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: [
                    Color(0xffFFEA75),
                    Color(0xffFEE66C),
                    Color(0xffFDD84E),
                    Color(0xffF8AF3C),
                    Color(0xffBD7611),
                  ],
                  stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                ).createShader(
                  const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                ),
            ),
          ),
          
          const SizedBox(height: 12),
          
          Expanded(
            child: Text(
              description,
              style: appTextTheme.displaySmall?.copyWith(
                color: Colors.white,
                height: 1.3,
              ),
              maxLines: null,
              overflow: TextOverflow.visible,
            ),
          ),
        ],
      ),
    );
  }
}