import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/user/model/user_model.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:pinput/pinput.dart';

@RoutePage()
class OtpVerificationPage extends ConsumerStatefulWidget {
  final String phoneNumber;

  const OtpVerificationPage({
    super.key,
    required this.phoneNumber,
  });

  @override
  ConsumerState<OtpVerificationPage> createState() =>
      _OtpVerificationPageState();
}

class _OtpVerificationPageState extends ConsumerState<OtpVerificationPage> {
  @override
  void dispose() {
    super.dispose();
  }

  Future<void> login() async {
    ref.read(isLoadingProvider.notifier).state = true;
    final res = await ref
        .read(userRepositoryProvider)
        .checkPhoneIsRegisteredOrNot(widget.phoneNumber);
    res.fold((l) {
      ref.read(isLoadingProvider.notifier).state = false;
      Fluttertoast.showToast(msg: l.message ?? 'Something went wrong');
    }, (isPhoneRegistered) async {
      if (isPhoneRegistered) {
        final res = await ref
            .read(userRepositoryProvider)
            .fetchUserDetails(widget.phoneNumber);
        res.fold((l) {
          ref.read(isLoadingProvider.notifier).state = false;
          Fluttertoast.showToast(msg: l.message ?? 'Something went wrong');
        }, (user) {
          setDataInPrefs(user);
          ref.read(isLoadingProvider.notifier).state = false;
          context.router.push(const HomeRoute());
        });
      } else {
        ref.read(isLoadingProvider.notifier).state = false;
        context.router.push(SignUpRoute(phoneNumber: widget.phoneNumber));
      }
    });
  }

  Future<void> setDataInPrefs(UserModel user) async {
    ref.read(sharedPrefsProvider).setBool(PrefKeys.isLoggedIn, true);
    ref.read(sharedPrefsProvider).setString(PrefKeys.userId, user.id! );
    ref
        .read(sharedPrefsProvider)
        .setString(PrefKeys.userPhoneNumber, user.phoneNumber ?? "");
    ref.read(sharedPrefsProvider).setString(PrefKeys.userFullName, user.name ?? "");
    ref.read(sharedPrefsProvider).setString(PrefKeys.email, user.email ?? "");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding.horizontal(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              verticalSpaceMedium,
              const _HeaderText(),
              _PhoneNumberDisplay(phoneNumber: widget.phoneNumber.substring(3)),
              verticalSpaceRegular,
              const OtpInput(),
              verticalSpaceMedium,
              Divider(
                height: 2,
                color: Colors.grey.shade700,
              ),
              verticalSpaceSmall,
              const _Timer(),
              const Spacer(),
              const _TermsAndConditions(),
              verticalSpaceRegular,
              _ConfirmButton(
                onPressed: login,
              ),
              verticalSpaceRegular,
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderText extends StatelessWidget {
  const _HeaderText();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Please enter the',
          style: appTextTheme.titleLarge?.copyWith(
            fontSize: 32.sp,
          ),
        ),
        Text(
          '4 digit code sent to',
          style: appTextTheme.titleLarge?.copyWith(
            fontSize: 32.sp,
          ),
        ),
      ],
    );
  }
}

class _PhoneNumberDisplay extends StatelessWidget {
  final String phoneNumber;

  const _PhoneNumberDisplay({required this.phoneNumber});

  @override
  Widget build(BuildContext context) {
    return Text(
      '+91 $phoneNumber',
      style: appTextTheme.titleLarge?.copyWith(
        color: AppColors.primary,
        fontSize: 32.sp,
      ),
    );
  }
}

class OtpInput extends StatelessWidget {
  const OtpInput();

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 70.w,
      height: 70.h,
      textStyle: appTextTheme.headlineMedium?.copyWith(
        fontSize: 24.sp,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.greyColor),
        borderRadius: BorderRadius.circular(12.r),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.primary, width: 2.w),
      ),
    );

    return Pinput(
      length: 4,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: focusedPinTheme,
      pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
      showCursor: true,
      onCompleted: (pin) {
        debugPrint('Pin: $pin');
      },
      hapticFeedbackType: HapticFeedbackType.lightImpact,
      cursor: const Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [],
      ),
      errorPinTheme: defaultPinTheme.copyWith(
        decoration: defaultPinTheme.decoration!.copyWith(
          border: Border.all(color: Colors.red),
        ),
      ),
    );
  }
}

class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '00:32',
          style: appTextTheme.bodySmall?.copyWith(
            color: AppColors.greyColor,
            fontSize: 14.sp,
          ),
        ),
        TextButton(
          onPressed: () {},
          child: Text(
            'Edit number',
            style: appTextTheme.bodySmall?.copyWith(
              color: Colors.grey.shade600,
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _TermsAndConditions extends StatelessWidget {
  const _TermsAndConditions();

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: appTextTheme.bodySmall?.copyWith(
          fontSize: 10,
          color: Colors.grey.shade700,
        ),
        children: [
          const TextSpan(text: 'By signing up, you agree to our '),
          TextSpan(
            text: 'Terms of Service',
            style: appTextTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: Colors.grey.shade900,
            ),
            recognizer: TapGestureRecognizer()..onTap = () {},
          ),
          const TextSpan(text: ', and '),
          TextSpan(
            text: 'Privacy Policy',
            style: appTextTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: Colors.grey.shade900,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                // Handle Privacy Policy tap
              },
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}

class _ConfirmButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const _ConfirmButton({required this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(isLoadingProvider);
    return ElevatedButton(
      onPressed: onPressed,
      child: isLoading
          ? SizedBox(
              width: 20.w,
              height: 20.h,
              child: const CircularProgressIndicator(
                color: Colors.white,
              ))
          : Text(
              'Confirm',
              style: appTextTheme.bodyMedium,
            ),
    );
  }
}
