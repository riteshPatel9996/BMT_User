import 'package:flutter/material.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../screens/bmt_club_page.dart';

class CouponCode extends StatelessWidget {
  const CouponCode({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 3,
              child: Image.asset(
                AppPaths.card3x,
                fit: BoxFit.cover,
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Got a coupon code?",
                    style: appTextTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: 48,
                      height: 1.2,
                    ),
                  ),
                  verticalSpaceMedium,
                  Text(
                    "Redeem now",
                    style: appTextTheme.titleMedium?.copyWith(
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
                          const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                        ),
                      decoration: TextDecoration.underline,
                      decorationColor: const Color(0xffBD7611),
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Center(
          child: Container(
            width: MediaQuery.of(context).size.width * .6,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0XFF61007D),
                    Color(0xffB000E3),
                  ]),
            ),
            child: const FrequentlyWidget(),
          ),
        ),
        verticalSpaceMedium,
        Center(
          child: Container(
            width: MediaQuery.of(context).size.width * .6,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0XFF61007D),
                    Color(0xffB000E3),
                  ]),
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
                )
              ],
            ),
          ),
        ),
      ],
    );
  }
}
