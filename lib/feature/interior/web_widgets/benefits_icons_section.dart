import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/text_theme.dart';

class BenefitsIconsSection extends StatelessWidget {
  final double maxWidth;

  const BenefitsIconsSection({
    required this.maxWidth,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 700;
    final isMediumScreen = screenSize.width >= 700 && screenSize.width < 1200;

    const benefits = [
      {
        'icon': SvgPaths.calendar,
        'title': 'On Time',
        'subtitle': 'Deliveries',
      },
      {
        'icon': SvgPaths.local_police,
        'title': 'Signature',
        'subtitle': 'BMT assurance',
      },
      {
        'icon': SvgPaths.setting,
        'title': 'Exclusive Discounts',
        'subtitle': 'on Maintenance Services',
      },
      {
        'icon': SvgPaths.handRupee,
        'title': 'Easy',
        'subtitle': 'No Cost EMI',
      },
      {
        'icon': SvgPaths.search,
        'title': 'Transparent',
        'subtitle': 'Pricing',
      },
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isSmallScreen
            ? screenSize.width * 0.05
            : isMediumScreen
                ? screenSize.width * 0.08
                : screenSize.width * 0.11,
        vertical: 24,
      ),
      child: isSmallScreen
          ? Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.spaceEvenly,
              children: _buildBenefitItems(benefits, isSmallScreen),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _buildBenefitItems(benefits, isSmallScreen),
            ),
    );
  }

  List<Widget> _buildBenefitItems(List<Map<String, String>> benefits, bool isSmallScreen) {
    return benefits.map((benefit) {
      final icon = benefit['icon'] as String;
      final title = benefit['title'] as String;
      final subtitle = benefit['subtitle'] as String;

      return Expanded(
        child:  Row(
          children: [
            SvgPicture.asset(
              icon,
              height: isSmallScreen ? 32 : 40,
              width: isSmallScreen ? 32 : 40,
              color: Color(0xffFF9800),
            ),
            horizontalSpaceSmall,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: appTextTheme.titleMedium?.copyWith(
                      color: Colors.black87,
                      fontSize: isSmallScreen ? 14 : 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: Colors.black54,
                      fontSize: isSmallScreen ? 12 : 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }).toList();
  }
} 