import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/bmt_club/web_widgets/additional_benefits_grid.dart';
import 'package:bookmytask/feature/bmt_club/web_widgets/benefits_grid.dart';
import 'package:bookmytask/feature/bmt_club/web_widgets/coupon_code.dart';
import 'package:bookmytask/feature/bmt_club/web_widgets/hero_section.dart';
import 'package:bookmytask/feature/bmt_club/web_widgets/testimonial_section.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../screens/bmt_club_page.dart';

class BmtClubBodyWeb extends StatelessWidget {
  const BmtClubBodyWeb({required this.maxWidth,super.key});
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return  Column(
      children: [
        const HeroSection(),
        verticalSpaceLarge,
        BenefitsGrid(
        ),
        isMobile ? verticalSpaceSemiLarge:verticalSpaceLarge120,
        const SignUpButtonWidget(),
        isMobile ? verticalSpaceSemiLarge:verticalSpaceLarge120,
        const BuildServiceCard(),
        isMobile ? verticalSpaceSemiLarge:verticalSpaceLarge120,
        Text(
          "Impressed already?",
          style: appTextTheme.titleLarge?.copyWith(
              fontSize: isMobile ? 24:isTablet ?36 :48, color: Colors.white),
          textAlign: TextAlign.center,
        ),
        isMobile ? verticalSpaceRegular:verticalSpaceSemiLarge,
        Text(
          "But wait! There's more!",
          style: appTextTheme.titleLarge?.copyWith(
            fontSize:isMobile ? 24:isTablet ?36 :48,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
        isMobile ? verticalSpaceSemiLarge:verticalSpaceLarge120,
        const AdditionalBenefitsGrid(
        ),
        isMobile ? verticalSpaceSemiLarge:verticalSpaceLarge120,
        const TestimonialSection(),
         isMobile || isTablet ? const CardWidgetMobile(): const CouponCode(),
        verticalSpaceLarge100,
      ],
    );
  }
}
