import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

final appTextTheme = const TextTheme().copyWith(
  titleLarge: const TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w500,
    fontSize: 32,
    color: AppColors.primary,
  ),
  labelLarge: const TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    fontSize: 48,
    color: Colors.white,
  ),
  labelMedium: const TextStyle(
    fontFamily: "NotoSans",
    fontWeight: FontWeight.w400,
    fontSize: 18,
    color: AppColors.orangeColor,
  ),
  titleMedium: const TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w500,
    fontSize: 24,
    color: AppColors.primary,
  ),
  displayMedium: TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    fontSize: 24,
    color: AppColors.greyColor2,
  ),
  titleSmall: const TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w500,
    fontSize: 16,
    color: AppColors.primary,
  ),
  bodySmall: const TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    fontSize: 16,
    color: AppColors.greyColor,
  ),
  headlineSmall: const TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    fontSize: 14,
    color: AppColors.blackColor,
  ),
  bodyMedium: const TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w500,
    fontSize: 18,
    color: AppColors.buttonTextColor,
  ),
  displaySmall: const TextStyle(
    fontFamily: "Ubuntu",
    fontWeight: FontWeight.w400,
    fontSize: 12,
    color: AppColors.buttonTextColor,
  ),
);
