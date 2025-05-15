import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class MembershipCard extends StatelessWidget {
  const MembershipCard({super.key});

  final List<String> benefits = const [
    'Dedicated Relationship Manager for support',
    '25% off up to Rs. 500 on your first booking (Club Members)',
    '10% cashback on all bookings after the first, up to Rs. 100',
    'Happy Hours: up to 50% off on popular services',
    'Priority booking and special offers',
  ];

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final horizontalPadding = isMobile ? 16.0 : isTablet ? 32.0 : MediaQuery.of(context).size.width * 0.12;
    final verticalPadding = isMobile ? 16.0 : isTablet ? 40.0 : 80.0;

    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF61007D),
                Color(0xFFB000E3),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: isTablet 
                ? _buildMobileLayout(context, isMobile)
                : _buildDesktopLayout(context),
          ),
        ),
        _buildCelebrationBanner(context),
      ],
    );
  }

  Widget _buildMobileLayout(BuildContext context, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(SvgPaths.bookMyTaskPlusIcon),
        const SizedBox(height: 16),
        Text(
          'Qorem ipsum dolor sit amet, consectetur adipiscing elit. Et iam eu turpis molestie, dictum est a, mattis tellus. ',
          style: appTextTheme.displayMedium?.copyWith(
            color: Colors.white70,
            fontSize: isMobile ? 16 : 18,
          ),
        ),
        verticalSpaceRegular,

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isMobile ? 4 : 6,
          mainAxisSpacing: isMobile ? 8 : 12,
          crossAxisSpacing: isMobile ? 8 : 12,
          children: List.generate(12, (index) => const _ImagePlaceholder()),
        ),

        verticalSpaceRegular,
        // Benefits list
        ..._buildBenefitsList(),
        const SizedBox(height: 16),
        // Responsive buy now button
        _buildBuyNowButton(),
      ],
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset(SvgPaths.bookMyTaskPlusIcon),
                  const SizedBox(height: 16),
                  Text(
                    'Qorem ipsum dolor sit amet, consectetur adipiscing elit. Et iam eu turpis molestie, dictum est a, mattis tellus. ',
                    style: appTextTheme.displayMedium?.copyWith(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                  verticalSpaceRegular,
                  ..._buildBenefitsList(),
                  const SizedBox(height: 24),
                  _buildBuyNowButton(),
                ],
              ),
            ),
            const SizedBox(width: 77),
            Expanded(
              flex: 3,
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                children:
                    List.generate(12, (index) => const _ImagePlaceholder()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _buildBenefitsList() {
    return [
      ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: benefits.length,
        itemBuilder: (context, index) {
          return _buildBenefitItem(benefits[index]);
        },
        separatorBuilder: (BuildContext context, int index) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Divider(
              color: AppColors.orangeColor,
              thickness: 1,
              height: 0,
            ),
          );
        },
      ),
    ];
  }

  Widget _buildBuyNowButton() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
        final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
        final screenWidth = MediaQuery.of(context).size.width;
        
        // Calculate button sizing based on container width
        final buyButtonWidthRatio = isMobile ? 0.4 : 0.45;
        final buyButtonWidth = constraints.maxWidth * buyButtonWidthRatio;
        
        // Calculate responsive padding
        final horizontalPadding = screenWidth * 0.03;
        
        return Container(
          decoration: BoxDecoration(
            color: const Color(0XFFa34dbb),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              width: 1.5,
              color: const Color(0xFFFEEA75),
            ),
          ),
          child: Stack(
            alignment: Alignment.centerRight,
            children: [
              // Left text with proper padding for overlap
              Padding(
                padding: EdgeInsets.only(
                  left: horizontalPadding,
                  right: buyButtonWidth + horizontalPadding,
                  top: 16,
                  bottom: 16,
                ),
                child: Center(
                  child: Text(
                    'Save upto ₹24,000 a year',
                    style: appTextTheme.labelMedium?.copyWith(
                      color: Colors.white,
                      fontSize: isMobile ? 14 : isTablet ? 16 : 18,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: buyButtonWidth,
                  padding: EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: horizontalPadding,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFFEEA75),
                        Color(0xFFFEE66C),
                        Color(0xFFFDD84E),
                        Color(0xFFF8AF3C),
                        Color(0xFFBD7611),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Buy Now @599',
                        style: appTextTheme.displayMedium?.copyWith(
                          color: AppColors.primary,
                          fontSize: isMobile ? 16 : isTablet ? 18 : 20,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildBenefitItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SvgPicture.asset(SvgPaths.membershipTickIcon),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: appTextTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildCelebrationBanner(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final horizontalPadding = isMobile ? 16.0 : isTablet ? 32.0 : MediaQuery.of(context).size.width * 0.12;
    
    return Container(
      width: double.infinity,
      height: 56,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFFFBB00),
            Color(0xFFFF9800),
          ],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Row(
        children: [
          SvgPicture.asset(SvgPaths.awardStarIcon),
          const SizedBox(width: 8),
          Text(
            'Celebrating 10 years of excellence',
            style: appTextTheme.titleLarge
                ?.copyWith(
                  color: Colors.white, 
                  fontSize: isMobile ? 16 : isTablet ? 18 : 20,
                ),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 1),
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
