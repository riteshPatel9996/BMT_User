import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

import '../constants/paths.dart';
import '../theme/app_colors.dart';
import '../theme/text_theme.dart';
import '../utility/design_utility.dart';

class BmtAssuranceSectionWeb extends StatelessWidget {
  const BmtAssuranceSectionWeb({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    final isTablet = screenWidth > 600 && screenWidth <= 900;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.primary),
            borderRadius: BorderRadius.circular(12),
          ),
          child: isMobile
              ? _buildMobileAssurance()
              : isTablet
              ? _buildTabletAssurance()
              : _buildDesktopAssurance(),
        ),
        verticalSpaceSmall,
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '*Terms and conditions apply',
            style: appTextTheme.displaySmall?.copyWith(
              fontSize: 10,
              color: AppColors.secondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileAssurance() {
    return Column(
      children: [
        Text('BMT assurance', style: appTextTheme.labelMedium?.copyWith(color: AppColors.primary)),
        verticalSpaceMedium,
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          children: _buildAssuranceItems(),
        ),
      ],
    );
  }

  Widget _buildTabletAssurance() {
    return Column(
      children: [
        Text('BMT assurance', style: appTextTheme.titleLarge?.copyWith(color: AppColors.primary)),
        verticalSpaceMedium,
        Wrap(
          spacing: 24,
          runSpacing: 24,
          alignment: WrapAlignment.spaceEvenly,
          children: _buildAssuranceItems(),
        ),
      ],
    );
  }

  Widget _buildDesktopAssurance() {
    return IntrinsicHeight(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text('BMT assurance', style: appTextTheme.titleLarge),
          horizontalSpaceMedium,
          ..._buildAssuranceItemsWithDividers(),
        ],
      ),
    );
  }

  List<Widget> _buildAssuranceItems() {
    return [
      _buildAssuranceItem('30 days service\nwarranty*', SvgPaths.calendar),
      _buildAssuranceItem('Transparent\npricing', SvgPaths.rupeeIcon),
      _buildAssuranceItem('Secure booking\nprocess', SvgPaths.secureBookingProcessIcon),
      _buildAssuranceItem('100% task\nsatisfaction', SvgPaths.familyStarIcon),
      _buildAssuranceItem('Task\ninsurance*', SvgPaths.local_police),
      _buildAssuranceItem('Verified by\nSecuritas', SvgPaths.verifiedBySecurity),
    ];
  }

  List<Widget> _buildAssuranceItemsWithDividers() {
    List<Widget> items = [];
    List<Widget> assuranceItems = _buildAssuranceItems();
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
        horizontalSpaceRegular,
        const VerticalDivider(color: Color(0xff6A6A6A)),
        horizontalSpaceRegular,
      ],
    );
  }

  Widget _buildAssuranceItem(String text, String icon) {
    return Flexible(
      flex: 2,
      child: Column(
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
            style: appTextTheme.labelMedium?.copyWith(color: AppColors.secondary),
          ),
        ],
      ),
    );
  }
}
