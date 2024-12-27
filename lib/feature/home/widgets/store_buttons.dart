import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 8),
      decoration: BoxDecoration(
        color: isBlack ? Colors.white : AppColors.primary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            iconPath,
            width: 30,
            height: 30,
            color: isBlack ? AppColors.blackColor2 : Colors.white,
          ),
          SizedBox(width: 2.sp),
          Column(
            children: [
              Text(
                'Download on the',
                style: appTextTheme.headlineSmall?.copyWith(
                    color: isBlack ? AppColors.blackColor2 : Colors.white,
                    fontSize: 10),
              ),
              Text(
                text,
                style: appTextTheme.bodyMedium?.copyWith(
                    color: isBlack ? AppColors.blackColor2 : Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
