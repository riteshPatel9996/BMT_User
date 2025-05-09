import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/feature/about_us/sub_screens/bmt_goals_page.dart';
import 'package:bookmytask/feature/about_us/sub_screens/hello_bmt_page.dart';
import 'package:bookmytask/feature/about_us/sub_screens/investor_relations_page.dart';
import 'package:bookmytask/feature/about_us/web_widgets/hello_bmt_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

class AboutUsBody extends ConsumerStatefulWidget {
  const AboutUsBody({super.key});

  @override
  ConsumerState<AboutUsBody> createState() => _AboutUsBodyState();
}

class _AboutUsBodyState extends ConsumerState<AboutUsBody> {
  int selectedIndex = 0;

  final List<String> tabTitles = [
    'Hello BMT!',
    'BMT Happy Community',
    'BMT GOALS',
    'Investor Relations'
  ];

  Widget _getSelectedContent() {
    switch (selectedIndex) {
      case 0:
        return const HelloBMTPage();
      case 1:
        return const BmtHappyCommunityWeb();
      case 2:
        return const BMTGoalsPage();
      case 3:
        return const InvestorRelationsPage();
      default:
        return const HelloBmtWeb();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: isMobile
                  ? 0
                  : isTablet
                      ? 1
                      : 80,
              runSpacing: 16,
              children: List.generate(
                tabTitles.length,
                (index) => _buildTabItem(index, isMobile),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            vertical: 24,
            horizontal: isMobile ? 16 : 32,
          ),
          child: Center(
            child: _getSelectedContent(),
          ),
        )
      ],
    );
  }

  Widget _buildTabItem(int index, bool isMobile) {
    final bool isSelected = selectedIndex == index;

    return InkWell(
      onTap: () => setState(() => selectedIndex = index),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 16 : 24,
          vertical: 8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tabTitles[index],
              style: TextStyle(
                fontSize: isMobile ? 14 : 16,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? const Color(0xFF662D91) : Colors.black87,
              ),
            ),
            if (isSelected)
              Container(
                margin: const EdgeInsets.only(top: 3),
                height: 2,
                width: _getTextWidth(
                  tabTitles[index],
                  TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                color: AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }

  double _getTextWidth(String text, TextStyle style) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity);

    return textPainter.width;
  }
}
