import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/store_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppPromotion extends StatelessWidget {
  const AppPromotion({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;
    return Container(
      color: AppColors.primary,
      child:
          isMobile ? const _BuildMobileLayout() : const _BuildDesktopLayout(),
    );
  }
}

class _BuildMobileLayout extends StatelessWidget {
  const _BuildMobileLayout({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          AppPaths.appRunningPic,
          fit: BoxFit.contain,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 45.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                        text: 'Countless ',
                        style: appTextTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        )),
                    TextSpan(
                      text: 'tasks.',
                      style: appTextTheme.titleLarge?.copyWith(
                        color: AppColors.orangeColor,
                      ),
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                        text: 'One ',
                        style: appTextTheme.titleLarge?.copyWith(
                          color: Colors.white,
                        )),
                    TextSpan(
                      text: 'Solution.',
                      style: appTextTheme.titleLarge?.copyWith(
                        color: AppColors.orangeColor,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                "Easily book and manage all your tasks in one place with the BookMyTask app.",
                style: appTextTheme.displayMedium
                    ?.copyWith(color: AppColors.purpleColor, fontSize: 18),
              ),
              verticalSpaceRegular,
              SizedBox(
                height: 40,
                child: TextField(
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '+91',
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: AppColors.greyColor2,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    suffixIcon: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orangeColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                        ),
                      ),
                      child: Text(
                        'Get the app',
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(10), // This makes it circular
                      borderSide: BorderSide.none, // Remove the default border
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                          color: AppColors
                              .primary), // Optional: add border color when focused
                    ),
                    hintText: 'Your phone number',
                    hintStyle: appTextTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.purpleColor),
                  ),
                ),
              ),
              verticalSpaceMedium,
              Row(
                children: [
                  const StoreButtons(
                      isBlack: true,
                      iconPath: SvgPaths.appStoreIcon,
                      text: 'App Store'),
                  horizontalSpaceSmall,
                  const StoreButtons(
                      isBlack: true,
                      iconPath: SvgPaths.playStoreIcon,
                      text: 'Google Play'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BuildDesktopLayout extends StatelessWidget {
  const _BuildDesktopLayout({
    super.key,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 30.w, vertical: 45.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                          text: 'Countless ', style: appTextTheme.labelLarge),
                      TextSpan(
                        text: 'tasks.',
                        style: appTextTheme.labelLarge?.copyWith(
                          color: AppColors.orangeColor,
                        ),
                      ),
                    ],
                  ),
                ),
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(text: 'One ', style: appTextTheme.labelLarge),
                      TextSpan(
                        text: 'Solution.',
                        style: appTextTheme.labelLarge?.copyWith(
                          color: AppColors.orangeColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  "Easily book and manage all your tasks in one place with the BookMyTask app.",
                  style: appTextTheme.displayMedium
                      ?.copyWith(color: AppColors.purpleColor),
                ),
                verticalSpaceLarge,
                SizedBox(
                  height: 40,
                  child: TextField(
                    decoration: InputDecoration(
                      fillColor: Colors.white,
                      filled: true,
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 20,
                        minHeight: 20,
                      ),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          '+91',
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: AppColors.greyColor2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      suffixIcon: ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.orangeColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 30,
                          ),
                        ),
                        child: Text(
                          'Get the app',
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(10), // This makes it circular
                        borderSide:
                            BorderSide.none, // Remove the default border
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(
                            color: AppColors
                                .primary), // Optional: add border color when focused
                      ),
                      hintText: 'Your phone number',
                      hintStyle: appTextTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w400,
                          color: AppColors.purpleColor),
                    ),
                  ),
                ),
                verticalSpaceLarge,
                Row(
                  children: [
                    const StoreButtons(
                        isBlack: true,
                        iconPath: SvgPaths.appStoreIcon,
                        text: 'App Store'),
                    horizontalSpaceSmall,
                    const StoreButtons(
                        isBlack: true,
                        iconPath: SvgPaths.playStoreIcon,
                        text: 'Google Play'),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Image.asset(
            AppPaths.appRunningPic,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}
