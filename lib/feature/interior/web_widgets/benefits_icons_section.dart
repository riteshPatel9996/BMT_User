import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../core/constants/paths.dart';
import '../../../core/theme/text_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BenefitsIconsSection extends StatelessWidget {
  const BenefitsIconsSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenSize = MediaQuery.of(context).size;

    const benefits = [
      {
        'icon': SvgPaths.calendar,
        'title': 'On Time',
        'subtitle': 'Deliveries',
        'color': Colors.red,
      },
      {
        'icon': SvgPaths.local_police,
        'title': 'Signature',
        'subtitle': 'BMT assurance',
        'color': Colors.pink,
      },
      {
        'icon': SvgPaths.setting,
        'title': 'Exclusive Discounts',
        'subtitle': 'on Maintenance Services',
        'color': Colors.blue,
      },
      {
        'icon': SvgPaths.handRupee,
        'title': 'Easy',
        'subtitle': 'No Cost EMI',
        'color': Colors.white,
      },
      {
        'icon': SvgPaths.search,
        'title': 'Transparent',
        'subtitle': 'Pricing',
        'color': Colors.green,
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: _buildBenefitItems(benefits),
      ),
    );
  }

  List<Widget> _buildBenefitItems(List<Map<String, dynamic>> benefits) {
    return benefits.map((benefit) {
      final icon = benefit['icon'] as String;
      final title = benefit['title'] as String;
      final subtitle = benefit['subtitle'] as String;
      final color = benefit['color'] as Color;

      return ColoredBox(
        color: Colors.red,
        child: Row(
          children: [
            Transform.scale(
              scale: 0.85,
              child: SvgPicture.asset(
                icon,
                height: 60,
                width: 60,
                fit: BoxFit.contain,
                color: const Color(0xffFF9800),
              ),
            ),
            horizontalSpaceRegular,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: appTextTheme.bodyMedium
                      ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.secondary),
                ),
                Text(
                  subtitle,
                  style: appTextTheme.bodyMedium
                      ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.secondary),
                ),
              ],
            ),
          ],
        ),
      );
    }).toList();
  }
}
