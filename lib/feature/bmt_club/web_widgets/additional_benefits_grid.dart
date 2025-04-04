import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class AdditionalBenefitsGrid extends StatelessWidget {
  final double maxWidth;

  const AdditionalBenefitsGrid({
    required this.maxWidth,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 700;
    final isMediumScreen = screenSize.width >= 700 && screenSize.width < 1200;

    final additionalBenefits = [
      {
        'title': 'Personal RM',
        'description': 'A dedicated manager to support you with bookings and task updates. Feel the VIP love!',
        'icon': SvgPaths.gradientConcierge,
      },
      {
        'title': 'Special Offers',
        'description': 'Get exclusive deals and promotions designed just for our awesome BMT Club members.',
        'icon': SvgPaths.gradientShopping,
      },
      {
        'title': 'Priority Service',
        'description': 'Skip the wait! Enjoy priority access during high-demand times and for newly launched services.',
        'icon': SvgPaths.gradientBookmark,
      },
      {
        'title': 'Exclusive Services',
        'description': 'Experience a little extra convenience with member only services. Because you deserve the best!',
        'icon': SvgPaths.gradientHome,
      },
      {
        'title': 'Superstar Club',
        'description': 'Our most exclusive invite-only club: unmatched rewards, cashbacks, and benefits!',
        'icon': SvgPaths.gradientStars,
      },
      {
        'title': 'Exclusive Coupons',
        'description': 'Unlock discount codes and special coupons, just for BMT Club members! Why pay full price?',
        'icon': SvgPaths.gradientToken,
      },
    ];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen
            ? screenSize.width * 0.05
            : isMediumScreen
                ? screenSize.width * 0.08
                : screenSize.width * 0.11,
      ),
      child: Column(
        children: [
          Text(
            "But wait! There's more!",
            style: appTextTheme.titleLarge?.copyWith(
              fontSize: 48,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          verticalSpaceLarge,
          Wrap(
            spacing: 24,
            runSpacing: 24,
            alignment: WrapAlignment.center,
            children: additionalBenefits.map((benefit) {
              return Container(
                width: isSmallScreen
                    ? maxWidth * 0.9
                    : (maxWidth - (screenSize.width * 0.22) - 48) / 3, // Account for padding and spacing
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
                        height: 40,
                        width: 40,
                        color: const Color(0xFFFFEA75),
                      ),
                    ),
                    verticalSpaceLarge,
                    Text(
                      benefit['title']!,
                      style: appTextTheme.titleSmall?.copyWith(
                        fontSize: 20,
                        height: 1.2,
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
                    verticalSpaceMedium,
                    Text(
                      benefit['description']!,
                      style: appTextTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontSize: 14,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
} 