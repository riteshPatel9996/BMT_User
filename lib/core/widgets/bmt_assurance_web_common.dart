import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/paths.dart';
import '../theme/app_colors.dart';
import '../theme/text_theme.dart';

class BmtAssuranceSectionWeb extends StatelessWidget {
   BmtAssuranceSectionWeb({super.key, this.titleFontSize=32});
  double? titleFontSize;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primary),
            borderRadius: BorderRadius.circular(12),
          ),
          child: _buildResponsiveAssurance(context,titleFontSize),
        ),
        const SizedBox(height: 8), // Fixed small vertical space
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '*Terms and conditions apply',
            style: appTextTheme.displaySmall?.copyWith(
              fontSize: kIsWeb ? 10 : 10.sp,
              color: AppColors.secondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResponsiveAssurance(BuildContext context,double? fontSize) {
    final screenWidth = MediaQuery.of(context).size.width;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Use the container width instead of screen width for better responsiveness
        final containerWidth = constraints.maxWidth;

        // Layout configuration based on container width
        final bool useRow = containerWidth > 900;
        final double spacing = containerWidth > 600 ? 24 : 16;
        final TextStyle? titleStyle = containerWidth > 600
            ? appTextTheme.titleLarge?.copyWith(color: AppColors.primary,fontSize: fontSize)
            : appTextTheme.labelMedium?.copyWith(color: AppColors.primary);

        if (useRow) {
          return IntrinsicHeight(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text('BMT Assurance', style: titleStyle),
                horizontalSpaceRegular,
                ..._buildAssuranceItemsWithDividers(),
              ],
            ),
          );
        } else {
          return Column(
            children: [
              Text('BMT Assurance', style: titleStyle),
              verticalSpaceRegular,
              Wrap(
                spacing: spacing,
                runSpacing: spacing,
                alignment: WrapAlignment.spaceEvenly,
                children: _getAssuranceItems(),
              ),
            ],
          );
        }
      },
    );
  }

  List<Widget> _getAssuranceItems() {
    final assuranceData = [
      {'text': '30 days service\nwarranty*', 'icon': SvgPaths.eventAvailableIcon},
      {'text': 'Transparent\npricing', 'icon': SvgPaths.rupeeIcon},
      {'text': 'Secure booking\nprocess', 'icon': SvgPaths.secureBookingProcessIcon},
      {'text': '100% task\nsatisfaction', 'icon': SvgPaths.familyStarIcon},
      {'text': 'Task\ninsurance*', 'icon': SvgPaths.local_police},
      {'text': 'Verified by\nSecuritas', 'icon': SvgPaths.verifiedBySecurity},
    ];

    return assuranceData.map((item) => _buildAssuranceItem(item['text']!, item['icon']!)).toList();
  }

  List<Widget> _buildAssuranceItemsWithDividers() {
    List<Widget> items = [];
    List<Widget> assuranceItems = _getAssuranceItems();

    for (int i = 0; i < assuranceItems.length; i++) {
      items.add(assuranceItems[i]);
      if (i < assuranceItems.length - 1) {
        items.add(_buildDivider());
      }
    }

    return items;
  }

  Widget _buildDivider() {
    return Row(
      children: [
        horizontalSpaceSmall,
        const VerticalDivider(color: Color(0xff6A6A6A)),
        horizontalSpaceSmall
      ],
    );
  }

  Widget _buildAssuranceItem(String text, String icon) {
    return Flexible(
      flex: 2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            icon,
            color: const Color(0xffFF9800),
            height: 24,
            width: 24,
          ),
          verticalSpaceRegular,
          Text(
            text,
            textAlign: TextAlign.center,
            style: appTextTheme.labelMedium?.copyWith(
                fontSize: kIsWeb ? 14 : 14.sp,
                color: AppColors.secondary),
          ),
        ],
      ),
    );
  }
}