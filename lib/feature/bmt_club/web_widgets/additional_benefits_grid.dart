import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/gradient_text_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdditionalBenefitsGrid extends StatelessWidget {
  const AdditionalBenefitsGrid({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    final additionalBenefits = [
      {
        'title': 'Personal RM',
        'description':
            'A dedicated manager to support you with bookings and task updates. Feel the VIP love!',
        'icon': SvgPaths.gradientConcierge,
      },
      {
        'title': 'Special Offers',
        'description':
            'Get exclusive deals and promotions designed just for our awesome BMT Club members.',
        'icon': SvgPaths.gradientShopping,
      },
      {
        'title': 'Priority Service',
        'description':
            'Skip the wait! Enjoy priority access during high-demand times and for newly launched services.',
        'icon': SvgPaths.gradientBookmark,
      },
      {
        'title': 'Exclusive Services',
        'description':
            'Experience a little extra convenience with member only services. Because you deserve the best!',
        'icon': SvgPaths.gradientHome,
      },
      {
        'title': 'Superstar Club',
        'description':
            'Our most exclusive invite-only club: unmatched rewards, cashbacks, and benefits!',
        'icon': SvgPaths.gradientStars,
      },
      {
        'title': 'Exclusive Coupons',
        'description':
            'Unlock discount codes and special coupons, just for BMT Club members! Why pay full price?',
        'icon': SvgPaths.gradientToken,
      },
    ];

    if (isMobile || isTablet) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: isTablet ? 20 : 16),
        child: Column(
          children: List.generate(3, (row) {
            final start = row * 2;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Expanded(child: _benefitCard(additionalBenefits[start],isMobile)),
                  const SizedBox(width: 16),
                  if (start + 1 < additionalBenefits.length)
                    Expanded(
                        child: _benefitCard(additionalBenefits[start + 1],isMobile)),
                ],
              ),
            );
          }),
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 250),
        child: Column(
          children: List.generate(2, (row) {
            final start = row * 3;
            return Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Row(
                children: [
                  Expanded(child: _benefitCard(additionalBenefits[start],isMobile)),
                  const SizedBox(width: 24),
                  if (start + 1 < additionalBenefits.length)
                    Expanded(
                        child: _benefitCard(additionalBenefits[start + 1],isMobile)),
                  const SizedBox(width: 24),
                  if (start + 2 < additionalBenefits.length)
                    Expanded(
                        child: _benefitCard(additionalBenefits[start + 2],isMobile)),
                ],
              ),
            );
          }),
        ),
      );
    }
  }

  Widget _benefitCard(Map<String, String> benefit,bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFEA75)),
        color: const Color(0xFF62027E),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: SvgPicture.asset(
              benefit['icon']!,
              height: isMobile? 40: 55,
              width: isMobile? 40: 55,
            ),
          ),
          isMobile ? verticalSpaceMediumLarge:verticalSpaceLarge100,
          GradientText(
            text: benefit['title']!,
            style: appTextTheme.titleMedium?.copyWith(
                  fontSize:isMobile ? (kIsWeb ? 16 : 16.sp) : (kIsWeb ? 24 : 24.sp),
                  height: 1.2,
                ) ??
                 TextStyle(fontSize: kIsWeb ? 20 : 20.sp, height: 1.2),
            gradientColors: const [
              Color(0xffFFEA75),
              Color(0xffFEE66C),
              Color(0xffFDD84E),
              Color(0xffF8AF3C),
              Color(0xffBD7611),
            ],
            stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
          ),
        isMobile ? verticalSpaceRegular:   verticalSpaceMedium,
          Text(
            benefit['description']!,
            style: appTextTheme.displaySmall?.copyWith(
              color: Colors.white,
              fontSize: isMobile ? 12:16,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}