
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/gradient_text_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ClubCardTask extends StatelessWidget {
  const ClubCardTask({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xff61007D),
            Color(0xffB000E3),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SvgPicture.asset(
                SvgPaths.bookMyTaskClubGroupIcon,
              ),
              isMobile
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Saved ₹ 120 with",
                          style: appTextTheme.bodyMedium
                              ?.copyWith(color: Colors.white),
                          softWrap: true,
                          overflow: TextOverflow.visible,
                        ),
                        verticalSpaceTiny,
                        GradientText(
                          text: "Club Membership",
                          style: appTextTheme.bodyMedium!.copyWith(
                            decoration: TextDecoration.underline,
                            decorationColor: const Color(0xFFF8AF3C),
                          ),
                          gradientColors: const [
                            Color(0xFFFFEA75),
                            Color(0xFFFEE66C),
                            Color(0xFFFDD84E),
                            Color(0xFFF8AF3C),
                            Color(0xFFBD7611),
                          ],
                        )
                      ],
                    )
                  : Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: Text(
                              "Saved ₹ 120 with",
                              style: appTextTheme.bodyMedium
                                  ?.copyWith(color: Colors.white),
                            ),
                          ),
                          horizontalSpaceTiny,
                          Flexible(
                            child: GradientText(
                              text: "Club Membership",
                              style: appTextTheme.bodyMedium!.copyWith(
                                decoration: TextDecoration.underline,
                                decorationColor: const Color(0xFFF8AF3C),
                              ),
                              gradientColors: const [
                                Color(0xFFFFEA75),
                                Color(0xFFFEE66C),
                                Color(0xFFFDD84E), // #FDD84E
                                Color(0xFFF8AF3C), // #F8AF3C
                                Color(0xFFBD7611), // #BD7611
                              ],
                            ),
                          )
                        ],
                      ),
                    )
            ],
          ),
          verticalSpaceRegular,
          Divider(
            height: 0,
            thickness: isMobile ? 2 : 1,
            color: Colors.white,
          ),
          verticalSpaceRegular,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Added for ₹50 for 3 months",
                style: appTextTheme.bodyMedium?.copyWith(
                    color: Colors.white, fontSize: isMobile ? 14 : 18),
              ),
              Container(
                decoration: BoxDecoration(
                    color: Colors.purpleAccent.withOpacity(.4),
                    border: Border.all(color: Colors.white),
                    borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 10 : 16, vertical: 16),
                  child: Text(
                    "Remove",
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: Colors.white),
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
