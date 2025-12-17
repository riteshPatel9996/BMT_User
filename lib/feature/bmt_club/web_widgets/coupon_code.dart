import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../screens/bmt_club_page.dart';

class CouponCode extends StatelessWidget {
  const CouponCode({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenWidth = MediaQuery.of(context).size.width;

    // Define constants to avoid repeated calculations

    const gradientColors = [Color(0XFF61007D), Color(0xffB000E3)];


    // Use RepaintBoundary for complex gradients to optimize rendering
    final frequentlyWidgetContainer = RepaintBoundary(
      child: Column(
        children: [
          Container(
            width: screenWidth * 0.58,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: gradientColors,
              ),
            ),
            child: const FrequentlyWidget(),
          ),
        ],
      ),
    );

    // Calculate responsive height

    return Column(
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * .95,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Image.asset(
                      AppPaths.card4x,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(
                            "Got a coupon code?",
                            style: appTextTheme.titleLarge?.copyWith(fontSize: kIsWeb ? 48 : 48.sp,color: Colors.white),
                          ),
                        ),
                        verticalSpaceMedium,
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [
                              Color(0xffFFEA75),
                              Color(0xffFEE66C),
                              Color(0xffFDD84E),
                              Color(0xffF8AF3C),
                              Color(0xffBD7611),
                            ],
                            stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                          ).createShader(bounds),
                          child: Text(
                            "Redeem now",
                            textAlign: TextAlign.center,
                            style: appTextTheme.labelMedium?.copyWith(
                              color: Colors.white,
                              decoration: TextDecoration.underline,
                              decorationColor: const Color(0xffBD7611),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Optimize positioned widget
              Positioned(
                bottom: -470,
                left: 0,
                right: 0,
                child: Center(
                  child: frequentlyWidgetContainer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          height: 500,
        ),
        Container(
          width: screenWidth * 0.58,
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradientColors,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  "Terms & Conditions",
                  style: appTextTheme.titleLarge?.copyWith(color: Colors.white),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down_sharp,
                color: Colors.white,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
