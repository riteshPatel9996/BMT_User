import 'package:bookmytask/feature/bmt_club/web_widgets/subheader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class HeroSection extends StatelessWidget {
  final double maxWidth;

  const HeroSection({
    required this.maxWidth,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 700;
    final isMediumScreen = screenSize.width >= 700 && screenSize.width < 1200;

    return Column(
      children: [
        Stack(
          children: [
            SubHeader(
              maxWidth: maxWidth,
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: screenSize.height * 0.08,
                horizontal: isSmallScreen
                    ? screenSize.width * 0.05
                    : isMediumScreen
                        ? screenSize.width * 0.08
                        : screenSize.width * 0.11,
              ),
              child: Row(
                children: [
                 SvgPicture.asset(
                      SvgPaths.bookMyTaskClubGroupIcon,
                      height: isSmallScreen
                          ? screenSize.height * 0.04
                          : isMediumScreen
                              ? screenSize.height * 0.05
                              : screenSize.height * 0.07,
                      width: isSmallScreen
                          ? screenSize.width * 0.2
                          : isMediumScreen
                              ? screenSize.width * 0.18
                              : screenSize.width * 0.15,
                    ),
                  horizontalSpaceSmall,
                  Flexible(
                    child: Image.asset(
                      AppPaths.maskGroup3x,
                      height: isSmallScreen
                          ? screenSize.height * 0.3
                          : isMediumScreen
                              ? screenSize.height * 0.45
                              : screenSize.height * 0.6,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: screenSize.height * 0.01,
              left: isSmallScreen
                  ? screenSize.width * 0.2
                  : isMediumScreen
                      ? screenSize.width * 0.25
                      : screenSize.width * 0.3,
              child: Column(
                children: [
                  Container(
                    width: isSmallScreen
                        ? maxWidth * 0.6
                        : isMediumScreen
                            ? maxWidth * 0.4
                            : maxWidth * 0.4,
                    padding: EdgeInsets.symmetric(
                      vertical: screenSize.height * 0.02,
                      horizontal: isSmallScreen ? 16.0 : 16.0,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFFEA75)),
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Exclusive Membership ',
                          style: appTextTheme.titleLarge?.copyWith(  foreground: Paint()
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
                              const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                            ),)
                        ),
                      ),
                    ),
                  ),
                  verticalSpaceSmall,
                  Container(
                    width: isSmallScreen
                        ? maxWidth * 0.6
                        : isMediumScreen
                            ? maxWidth * 0.4
                            : maxWidth * 0.4,
                    padding: EdgeInsets.symmetric(
                      vertical: screenSize.height * 0.02,
                      horizontal: isSmallScreen ? 16.0 : 16.0,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFEA75), Color(0xFFBD7611)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Save more than ₹12000 Annually',
                          style: appTextTheme.titleLarge
                        ),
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
