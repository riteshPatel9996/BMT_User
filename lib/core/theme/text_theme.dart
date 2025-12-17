import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

final appTextTheme = const TextTheme().copyWith(
  titleLarge:  TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0,
    fontSize:kIsWeb ? 32: 32.sp,
    color: AppColors.primary,
  ),
  labelLarge: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    fontSize: kIsWeb ? 48 :48.sp,
    color: Colors.white,
  ),
  labelMedium: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    fontSize: kIsWeb ? 18 : 18.sp,
    color: AppColors.orangeColor,
  ),
  titleMedium: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0,
    fontSize:kIsWeb ? 24 : 24.sp,
    color: AppColors.primary,
  ),
  displayMedium: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    fontSize:kIsWeb ? 24: 24.sp,
    color: AppColors.greyColor2,
  ),
  titleSmall: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0,
    fontSize:kIsWeb ? 16 : 16.sp,
    color: AppColors.primary,
  ),
  bodySmall: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    fontSize:kIsWeb ? 16 : 16.sp,
    color: AppColors.thirdColor,
  ),
  headlineSmall: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    fontSize:kIsWeb ? 14: 14.sp,
    color: AppColors.blackColor,
  ),
  bodyMedium: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w500,
    height: 1.2,
    letterSpacing: 0,
    fontSize:kIsWeb ? 18 : 18.sp,
    color: AppColors.buttonTextColor,
  ),
  displaySmall: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    height: 1.2,
    letterSpacing: 0,
    fontSize:kIsWeb ? 12 : 12.sp,
    color: AppColors.buttonTextColor,
  ),
);
