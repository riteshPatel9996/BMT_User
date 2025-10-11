import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/user/model/user_model.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:bookmytask/feature/auth/services/otp_service.dart';
import 'package:bookmytask/feature/auth/widgets/otp_timer.dart';
import 'package:bookmytask/feature/auth/widgets/otp_input_field.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fluttertoast/fluttertoast.dart';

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
  final TextEditingController _otpController = TextEditingController();
  final GlobalKey<OtpTimerState> _timerKey = GlobalKey<OtpTimerState>();

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _resendOtp() async {
    final otpService = ref.read(otpServiceProvider);
    final success = await otpService.sendOtp(widget.phoneNumber, resend: true);

    if (success) {
      _timerKey.currentState?.resetTimer();
    }
  }

  Future<void> _verifyAndLogin() async {
    final otp = _otpController.text.trim();
    final otpService = ref.read(otpServiceProvider);

    if (!otpService.validateOtp(otp, 4)) {
      return;
    }

    final otpVerified = await otpService.verifyOtp(widget.phoneNumber, otp);

    if (!otpVerified) {
      return;
    }

    // OTP verified successfully, now proceed with login
    // await _proceedWithLogin();
  }

  Future<void> _proceedWithLogin() async {
    ref.read(isLoadingProvider.notifier).state = true;

    try {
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
    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      Fluttertoast.showToast(msg: 'An error occurred. Please try again.');
    }
  }

  Future<void> setDataInPrefs(UserModel user) async {
    ref.read(prefsProvider).setBool(PrefKeys.isLoggedIn, true);
    ref.read(prefsProvider).setString(PrefKeys.userId, user.id!);
    ref
        .read(prefsProvider)
        .setString(PrefKeys.userPhoneNumber, user.phoneNumber ?? "");
    ref.read(prefsProvider).setString(PrefKeys.userFullName, user.name ?? "");
    ref.read(prefsProvider).setString(PrefKeys.email, user.email ?? "");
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
              OtpInputField(
                controller: _otpController,
                onCompleted: (otp) => _verifyAndLogin(),
              ),
              verticalSpaceMedium,
              Divider(
                height: 2,
                color: Colors.grey.shade700,
              ),
              verticalSpaceSmall,
              OtpTimer(
                key: _timerKey,
                onResend: _resendOtp,
                onEditNumber: () {
                  context.router.pop();
                },
              ),
              const Spacer(),
              const _TermsAndConditions(),
              verticalSpaceRegular,
              _ConfirmButton(
                onPressed: _verifyAndLogin,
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
