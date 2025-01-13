import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class WalletCard extends StatelessWidget {
  final Color startColor;
  final Color endColor;
  final String? title;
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
     this.title,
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
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            (isTrue == true)
                ? SvgPicture.asset(
                    SvgPaths.bookMyTaskClubGroupIcon,
                    height: 25,
                    width: 95,
                  )
                : Text(title?? "",
                    style: appTextTheme.bodySmall?.copyWith(
                      color: isTitle == true
                          ? const Color(0xff6A6A6A)
                          : Colors.white,
                      fontWeight: FontWeight.w600,
                    )),
            (isTrue == true)? const SizedBox.shrink() :verticalSpaceSmall,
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
