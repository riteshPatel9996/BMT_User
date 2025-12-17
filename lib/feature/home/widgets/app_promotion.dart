import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/store_buttons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/utility/url_launcher_utility.dart';

class AppPromotion extends StatelessWidget {
  const AppPromotion({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = !ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);

    return Container(
      color: AppColors.primary,
      child:
          isDesktop ? const _BuildDesktopLayout() : const _BuildMobileLayout(),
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
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 30.h),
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
                          fontSize: kIsWeb ? 26 : 26.sp,
                        )),
                    TextSpan(
                      text: 'tasks.',
                      style: appTextTheme.titleLarge?.copyWith(
                        color: AppColors.orangeColor,
                        fontSize: kIsWeb ? 26 : 26.sp,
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
                          fontSize: kIsWeb ? 26 : 26.sp,
                        )),
                    TextSpan(
                      text: 'Solution.',
                      style: appTextTheme.titleLarge?.copyWith(
                        color: AppColors.orangeColor,
                        fontSize: kIsWeb ? 26 : 26.sp,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                "Easily book and manage all your tasks in one place with the BookMyTask app.",
                style: appTextTheme.displayMedium
                    ?.copyWith(color: AppColors.purpleColor, fontSize: kIsWeb ? 14 : 14.sp),
              ),
              verticalSpaceSmall,
              SizedBox(
                height: 40,
                child: TextField(
                  style: appTextTheme.headlineSmall
                      ?.copyWith(color: AppColors.purpleColor),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        '+91',
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: AppColors.greyColor2,
                          fontWeight: FontWeight.w400,
                          fontSize: kIsWeb ? 14 : 14.sp,
                        ),
                      ),
                    ),
                    suffixIcon: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orangeColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                      ),
                      child: Text(
                        'Get the app',
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                          fontSize: kIsWeb ? 14 : 14.sp,
                        ),
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    hintText: 'Your phone number',
                    hintStyle: appTextTheme.headlineSmall
                        ?.copyWith(color: AppColors.purpleColor),
                  ),
                ),
              ),
              verticalSpaceSmall,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  InkWell(
                    onTap: () async {
                      const url =
                          "https://apps.apple.com/in/app/bmt-book-my-task/id6746551804";
                      UrlLauncherUtility.launchStore(context, url);
                    },
                    child: const StoreButtons(
                        isBlack: true,
                        iconPath: SvgPaths.appStoreIcon,
                        text: 'App Store'),
                  ),
                  InkWell(
                    onTap: () {
                      const url =
                          "https://play.google.com/store/apps/details?id=com.bookmytask.com&pcampaignid=web_share";
                      UrlLauncherUtility.launchStore(context, url);
                    },
                    child: const StoreButtons(
                        isBlack: true,
                        iconPath: SvgPaths.playStoreIcon,
                        text: 'Google Play'),
                  ),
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
    return Container(
      width: double.infinity,
      child: Row(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * .45,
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
                  verticalSpaceMedium,
                  Text(
                    "Easily book and manage all your tasks in one place with the BookMyTask app.",
                    style: appTextTheme.displayMedium
                        ?.copyWith(color: const Color(0XFFDFC9E4)),
                  ),
                  verticalSpaceLarge,
                  SizedBox(
                    height: 40,
                    child: TextField(
                      style: appTextTheme.headlineSmall
                          ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.primary),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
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
                              fontSize: kIsWeb ? 18 : 18.sp,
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
                              fontSize: kIsWeb ? 18 : 18.sp,
                            ),
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.primary),
                        ),
                        hintText: 'Your phone number',
                        hintStyle: appTextTheme.headlineSmall?.copyWith(
                            fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.purpleColor),
                      ),
                    ),
                  ),
                  verticalSpaceLarge,
                   Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      InkWell(
                        onTap: (){
                          const url =
                              "https://apps.apple.com/in/app/bmt-book-my-task/id6746551804";
                          UrlLauncherUtility.launchStore(context, url);
                        },
                        child: const StoreButtons(
                            isBlack: true,
                            iconPath: SvgPaths.appStoreIcon,
                            text: 'App Store'),
                      ),
                      InkWell(
                        onTap: (){
                          const url =
                              "https://play.google.com/store/apps/details?id=com.bookmytask.com&pcampaignid=web_share";
                          UrlLauncherUtility.launchStore(context, url);
                        },
                        child: const StoreButtons(
                            isBlack: true,
                            iconPath: SvgPaths.playStoreIcon,
                            text: 'Google Play'),
                      ),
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
      ),
    );
  }
}
