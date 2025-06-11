import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/feature/home/widgets/home_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenSize = MediaQuery.of(context).size;

    return Column(
      children: [
        isTablet || isMobile
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  children: [
                    verticalSpaceRegular,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          splashColor: Colors.transparent,
                          focusColor: Colors.transparent,
                          hoverColor: Colors.transparent,
                          onTap: () {
                            final currentRoute = context.router.current.name;
                            if (currentRoute != HomeRoute.name) {
                              context.router.replaceAll([const HomeRoute()]);
                            }
                          },
                          child: SvgPicture.asset(
                            SvgPaths.bookMyTaskClubGroupIcon,
                            height: 40,
                          ),
                        ),
                        const Icon(
                          Icons.person_outline_outlined,
                          color: Colors.white,
                          size: 30,
                        )
                      ],
                    ),
                    verticalSpaceSemiLarge,
                    Image.asset(
                      AppPaths.maskGroup3x,
                    ),
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFFEA75)),
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Exclusive Membership ',
                              style: appTextTheme.titleLarge?.copyWith(
                                fontSize: isMobile
                                    ? 24
                                    : isTablet
                                        ? 28
                                        : 32,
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
                                    const Rect.fromLTWH(0.0, 0.0, 800.0,
                                        100.0), // wider and taller
                                  ),
                              )),
                        ),
                      ),
                    ),
                    verticalSpaceSmall,
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFEA75), Color(0xFFBD7611)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('Save more than ₹12000 Annually',
                              style: appTextTheme.titleLarge?.copyWith(
                                  fontSize: isMobile
                                      ? 24
                                      : isTablet
                                          ? 28
                                          : 32)),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Stack(
                children: [
                  Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      color: Colors.white,
                      child: const HomeAppBar()),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: screenSize.height * 0.12,
                      horizontal: 121,
                    ),
                    child: Row(
                      children: [
                        SvgPicture.asset(
                          SvgPaths.bookMyTaskClubGroupIcon,
                          width: 220,
                          height: 55,
                        ),
                        horizontalSpaceSmall,
                        Flexible(
                          child: Image.asset(
                            AppPaths.maskGroup3x,
                            height: 455,
                            width: 725,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: screenSize.width * .3,
                    bottom: 0,
                    child: Column(
                      children: [
                        Container(
                          width: 560,
                          height: 54,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFEA75)),
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Exclusive Membership ',
                                  style: appTextTheme.titleLarge?.copyWith(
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
                                        const Rect.fromLTWH(0.0, 0.0, 800.0,
                                            100.0), // wider and taller
                                      ),
                                  )),
                            ),
                          ),
                        ),
                        verticalSpaceSmall,
                        Container(
                          width: 560,
                          height: 54,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFEA75), Color(0xFFBD7611)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Save more than ₹12000 Annually',
                                  style: appTextTheme.titleLarge),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ],
    );
  }
}
