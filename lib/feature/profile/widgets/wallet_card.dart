import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class WalletCard extends StatelessWidget {
  final Color startColor;
  final Color endColor;
  final String title;
  String? subtitle;
  final String action;
  final IconData icon;
  bool? isTrue;
  bool? isTitle;
  bool? isPrice;

  WalletCard({
    super.key,
    required this.startColor,
    required this.endColor,
    required this.title,
    required this.action,
    required this.icon,
    this.isTrue,
    this.isTitle,
    this.isPrice,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [startColor, endColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title,
                style: (isTrue == true)
                    ? appTextTheme.titleSmall?.copyWith(
                        foreground: Paint()
                          ..style = PaintingStyle.fill
                          ..shader = const LinearGradient(
                            colors: [
                              Color(0xFFFFEA75),
                              Color(0xFFFEE66C),
                              Color(0xFFFDD84E),
                              Color(0xFFF8AF3C),
                              Color(0xFFBD7611),
                            ],
                            stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                          ).createShader(
                            const Rect.fromLTWH(0.0, 10.0, 120.0, 150.0),
                          ),
                        fontWeight: FontWeight.w600,
                      )
                    : appTextTheme.bodySmall?.copyWith(
                        color: isTitle == true
                            ? const Color(0xff6A6A6A)
                            : Colors.white,
                        fontWeight: FontWeight.w600,
                      )),
            (isTrue == true)
                ? Container(
                    width: 85,
                    decoration: const BoxDecoration(
                        gradient: LinearGradient(
                      colors: [
                        Color(0xFFFFEA75),
                        Color(0xFFF8AF3C),
                      ],
                    )),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 4.0),
                      child: Text(
                        "C L U B",
                        style: appTextTheme.titleSmall?.copyWith(fontSize: 12),
                      ),
                    ),
                  )
                : verticalSpaceRegular,
            verticalSpaceSmall,
            (isPrice == true)
                ? const SizedBox.shrink()
                : Text(
                    subtitle ?? "",
                    style: appTextTheme.titleSmall?.copyWith(
                        color: (isTitle == true)
                            ? const Color(0xff6A6A6A)
                            : Colors.white),
                  ),
            verticalSpaceRegular,
            Row(
              children: [
                Text(
                  action,
                  style: appTextTheme.displaySmall?.copyWith(
                      color:
                          (isTrue == true) ? Colors.white : AppColors.primary),
                ),
                Icon(
                  icon,
                  color: (isTrue == true) ? Colors.white : AppColors.primary,
                  size: 16,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
