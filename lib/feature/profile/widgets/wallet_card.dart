import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
  Function()? onPressed;
  Function()? textOnTap;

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
    this.onPressed,
    this.textOnTap
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [startColor, endColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
          child: Column(
            mainAxisSize:
                MainAxisSize.min, // Important: allows column to size to content
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              (isTrue == true)
                  ? SvgPicture.asset(
                      SvgPaths.bookMyTaskClubGroupIcon,
                      height: 25,
                      width: 95,
                    )
                  : kIsWeb
                      ? FittedBox(
                          child: Text(title ?? "",
                              style: appTextTheme.bodySmall?.copyWith(
                                color: isTitle == true
                                    ? const Color(0xff6A6A6A)
                                    : Colors.white,
                                fontSize: kIsWeb ? 18 : 18.sp
                              )),
                        )
                      : Text(title ?? "",
                          style: appTextTheme.bodySmall?.copyWith(
                            color: isTitle == true
                                ? const Color(0xff6A6A6A)
                                : Colors.white,
                          )),
              (isTrue == true) ? const SizedBox.shrink() : verticalSpaceSmall,
              verticalSpaceSmall,
              (isPrice == true)
                  ? const SizedBox.shrink()
                  : Flexible(
                      child: Text(
                        subtitle ?? "",
                        style: appTextTheme.titleSmall?.copyWith(
                            color: (isTitle == true)
                                ? const Color(0xff6A6A6A)
                                : Colors.white),
                      ),
                    ),
              verticalSpaceRegular,
              InkWell(
                onTap: textOnTap,
                child: FittedBox(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        action,
                        style: appTextTheme.displaySmall?.copyWith(
                            color: (isTrue == true)
                                ? Colors.white
                                : AppColors.primary),
                      ),
                      Icon(
                        icon,
                        color:
                            (isTrue == true) ? Colors.white : AppColors.primary,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
