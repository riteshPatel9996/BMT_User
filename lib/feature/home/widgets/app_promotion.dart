import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/guest_login_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/store_buttons.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/utility/url_launcher_utility.dart';

class AppPromotion extends ConsumerWidget {
  const AppPromotion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = !ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);

    return Container(
      color: AppColors.primary,
      child:
          isDesktop ? const _BuildDesktopLayout() : const _BuildMobileLayout(),
    );
  }
}

class _BuildMobileLayout extends ConsumerStatefulWidget {
  const _BuildMobileLayout();

  @override
  ConsumerState<_BuildMobileLayout> createState() => _BuildMobileLayoutState();
}

class _BuildMobileLayoutState extends ConsumerState<_BuildMobileLayout> {
  final TextEditingController _phoneController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendAppDownloadSms() async {
    if (!AuthGuard.requireAuth(context, ref)) return;

    final phone = _phoneController.text.trim();
    final validationError = AppUtils.phoneValidation(phone);
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      const appDownloadUrl = 'https://bookmytask.onelink.me/ay0F/0558u769';
      final result = await ref.read(profileRepositoryProvider).sendReferralSms(
            phone: phone,
            referralUrl: appDownloadUrl,
          );

      result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to send SMS: ${failure.message}')),
            );
          }
        },
        (success) {
          if (mounted) {
            _phoneController.clear();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('App download link sent successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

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
                  controller: _phoneController,
                  style: appTextTheme.headlineSmall
                      ?.copyWith(color: AppColors.purpleColor),
                  keyboardType: TextInputType.number,
                  maxLength: 10,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    counterText: '',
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
                      onPressed: _isLoading ? null : _sendAppDownloadSms,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orangeColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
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

class _BuildDesktopLayout extends ConsumerStatefulWidget {
  const _BuildDesktopLayout();

  @override
  ConsumerState<_BuildDesktopLayout> createState() => _BuildDesktopLayoutState();
}

class _BuildDesktopLayoutState extends ConsumerState<_BuildDesktopLayout> {
  final TextEditingController _phoneController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendAppDownloadSms() async {
    if (!AuthGuard.requireAuth(context, ref)) return;

    final phone = _phoneController.text.trim();
    final validationError = AppUtils.phoneValidation(phone);
    if (validationError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(validationError)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      const appDownloadUrl = 'https://bookmytask.onelink.me/ay0F/0558u769';
      final result = await ref.read(profileRepositoryProvider).sendReferralSms(
            phone: phone,
            referralUrl: appDownloadUrl,
          );

      result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to send SMS: ${failure.message}')),
            );
          }
        },
        (success) {
          if (mounted) {
            _phoneController.clear();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('App download link sent successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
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
                      controller: _phoneController,
                      style: appTextTheme.headlineSmall
                          ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.primary),
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        counterText: '',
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
                          onPressed: _isLoading ? null : _sendAppDownloadSms,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.orangeColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 30,
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  height: 16,
                                  width: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                )
                              : Text(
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
