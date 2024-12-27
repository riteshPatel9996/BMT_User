import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobileLayout = constraints.maxWidth < 800;
        final horizontalPadding =isMobileLayout ? 16.0 : MediaQuery.of(context).size.width * 0.12;
        final verticalPadding = isMobileLayout ? 16.h : 80.h;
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
                padding: EdgeInsets.all(isMobileLayout ? 16.0 : 24.0).copyWith(
                  left: horizontalPadding,
                  right: horizontalPadding,
                  top: verticalPadding,
                  bottom: verticalPadding,
                ),
                child: isMobileLayout
                    ? _buildMobileLayout(context)
                    : _buildDesktopLayout(context),
              ),
            ),
            _buildCelebrationBanner(context),
          ],
        );
      },
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(SvgPaths.bookMyTaskPlusIcon),
        const SizedBox(height: 16),
        Text(
          'Qorem ipsum dolor sit amet...',
          style: appTextTheme.displayMedium?.copyWith(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
        verticalSpaceRegular,

        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: List.generate(12, (index) => const _ImagePlaceholder()),
        ),

        verticalSpaceRegular,
        // Benefits list
        ..._buildBenefitsList(),
        const SizedBox(height: 16),
        // Images grid showing all 12 boxes

        const SizedBox(height: 16),
        // Responsive buy now button
        _buildBuyNowButton(true),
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
                    'Qorem ipsum dolor sit amet...',
                    style: appTextTheme.displayMedium?.copyWith(
                      color: Colors.white70,
                      fontSize: 18,
                    ),
                  ),
                  verticalSpaceRegular,
                  ..._buildBenefitsList(),
                  const SizedBox(height: 24),
                  _buildBuyNowButton(false),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              flex: 2,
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
      SizedBox(
        height: 250.h,
        child: ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: benefits.length,
          itemBuilder: (context, index) {
            return _buildBenefitItem(benefits[index]);
          },
          separatorBuilder: (BuildContext context, int index) {
            return const Divider(
              color: AppColors.orangeColor,
              thickness: 1,
            );
          },
        ),
      ),
    ];
  }

  Widget _buildBuyNowButton(bool isMobile) {
    return Container(
      width: isMobile ? double.infinity : 431,
      height: 56,
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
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
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0XFFa34dbb),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Padding(
                padding: EdgeInsets.only(left: isMobile ? 8.0 : 16.0),
                child: Text(
                  'Save upto ₹24,000 a year',
                  style: appTextTheme.bodyMedium?.copyWith(
                    fontSize: isMobile ? 14 : 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            Container(
              height: 54,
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
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 16 : 32,
                    vertical: isMobile ? 8 : 16,
                  ),
                  minimumSize: const Size(0, 54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                ),
                child: Text(
                  'Buy Now @599',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: const Color(0xFF61007D),
                    fontWeight: FontWeight.w600,
                    fontSize: isMobile ? 16 : 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
    return Container(
      width: double.infinity,
      height: 56,
      padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * 0.12),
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
                ?.copyWith(color: Colors.white, fontSize: 18),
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
