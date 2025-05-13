import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class StoreButtons extends StatelessWidget {
  const StoreButtons(
      {super.key,
      required this.isBlack,
      required this.iconPath,
      required this.text});
  final bool isBlack;
  final String iconPath;
  final String text;

  @override
  Widget build(BuildContext context) {
    final isGooglePlay = text.contains('Google Play');
    final isDesktop = !ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    
    final maxWidth = isGooglePlay
        ? (isDesktop ? 190.0 : 160.0)
        : (isDesktop ? 170.0 : 140.0);
    
    final iconSize = isDesktop ? 30.0 : 24.0;
    final horizontalPadding = isDesktop ? 19.0 : 14.0;
    final verticalPadding = isDesktop ? 8.0 : 6.0;
    final fontSize = isDesktop ? 18.0 : 14.0;
    final smallFontSize = isDesktop ? 10.0 : 8.0;
    
    return Container(
      constraints: BoxConstraints(
        maxWidth: maxWidth,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding, 
        vertical: verticalPadding
      ),
      decoration: BoxDecoration(
        color: isBlack ? Colors.white : AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            iconPath,
            width: iconSize,
            height: iconSize,
            color: isBlack ? AppColors.blackColor2 : Colors.white,
          ),
          SizedBox(width: isDesktop ? 2.sp : 1.sp),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Download on the',
                  style: appTextTheme.headlineSmall?.copyWith(
                      color: isBlack ? AppColors.blackColor2 : Colors.white,
                      fontSize: smallFontSize),
                ),
                Text(
                  text,
                  style: appTextTheme.bodyMedium?.copyWith(
                      color: isBlack ? AppColors.blackColor2 : Colors.white,
                      fontSize: fontSize),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
