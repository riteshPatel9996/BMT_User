import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/utility/url_launcher_utility.dart';
import 'package:bookmytask/core/validation%20copy/validation.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/auth/provider/login_provider.dart';
import 'package:bookmytask/feature/auth/repository/auth_repository.dart';
import 'package:bookmytask/feature/auth/widgets/otp_timer.dart';
import 'package:bookmytask/feature/user/model/user_model.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:pinput/pinput.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/router/app_router.gr.dart';

class LoginWebModal extends ConsumerStatefulWidget {
  final Function(String phoneNumber)? onProceed;

  const LoginWebModal({
    super.key,
    this.onProceed,
  });

  @override
  ConsumerState<LoginWebModal> createState() => _LoginWebModalState();
}

class _LoginWebModalState extends ConsumerState<LoginWebModal> {
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final GlobalKey<OtpTimerState> _timerKey = GlobalKey<OtpTimerState>();
  final _formKey = GlobalKey<FormState>();
  bool _showOtpView = false;
  String _phoneNumber = '';

  @override
  void dispose() {
    _phoneNumberController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    ref.read(isLoadingProvider.notifier).state = true;

    try {
      final phoneNumber = "+91${_phoneNumberController.text.trim()}";
      final result =
          await ref.read(authRepositoryProvider).signUpWithPhone(phoneNumber);

      result.fold(
        (failure) {
          ref.read(isLoadingProvider.notifier).state = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
        },
        (success) {
          ref.read(isLoadingProvider.notifier).state = false;
          setState(() {
            _phoneNumber = phoneNumber;
            _showOtpView = true;
          });
        },
      );
    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred. Please try again.')),
      );
    }
  }

  Future<void> _resendOtp() async {
    ref.read(isLoadingProvider.notifier).state = true;

    try {
      final result =
          await ref.read(authRepositoryProvider).resendOtp(_phoneNumber);

      result.fold(
        (failure) {
          ref.read(isLoadingProvider.notifier).state = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
        },
        (success) {
          ref.read(isLoadingProvider.notifier).state = false;
          _timerKey.currentState?.resetTimer();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('OTP sent successfully')),
          );
        },
      );
    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Failed to resend OTP. Please try again.')),
      );
    }
  }

  Future<void> _verifyAndLogin() async {
    final otp = _otpController.text.trim();

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid 6-digit OTP')),
      );
      return;
    }

    ref.read(isLoadingProvider.notifier).state = true;

    try {
      final otpVerified = await ref.read(authRepositoryProvider).verifyPhoneOtp(
          phone: _phoneNumber, token: otp, type: OtpType.sms);
      otpVerified.fold(
        (failure) {
          ref.read(isLoadingProvider.notifier).state = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
        },
        (success) {
          // OTP verified successfully, now proceed with login
          _proceedWithLogin(success);
        },
      );
    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred. Please try again.')),
      );
    }
  }

  Future<void> _proceedWithLogin(AuthResponse authResponse) async {
    ref.read(isLoadingProvider.notifier).state = true;

    try {
      final res = await ref
          .read(userRepositoryProvider)
          .checkPhoneIsRegisteredOrNot(_phoneNumber);
      res.fold((l) {
        ref.read(isLoadingProvider.notifier).state = false;
        Fluttertoast.showToast(msg: l.message ?? 'Something went wrong');
      }, (isPhoneRegistered) async {
        if (isPhoneRegistered) {
          final res = await ref
              .read(userRepositoryProvider)
              .fetchUserDetailsByPhone(_phoneNumber);
          final user = res.fold((l) => throw Exception(l.message), (r) => r);
          await setDataInPrefs(user);
          await ref
              .read(authServiceProvider)
              .login(authResponse.user?.id ?? '');
          ref.invalidate(fetchCurrentUserProvider);
          ref.read(isLoadingProvider.notifier).state = false;
          if (mounted) {
            Navigator.of(context).pop();
            if (kIsWeb) {
              context.router.replace(const HomeRoute());
            } else {
              context.router.replaceAll([BottomNavBarRoute(currentIndex: 0)]);
            }
          }
        } else {
          ref.invalidate(fetchCurrentUserProvider);
          ref.read(isLoadingProvider.notifier).state = false;
          if (mounted) {
            Navigator.of(context).pop();
            context.router.push(SignUpRoute(
                phoneNumber: _phoneNumber,
                uid: authResponse.user?.id ?? ''));
          }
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

  void _goBackToPhoneInput() {
    setState(() {
      _showOtpView = false;
      _otpController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return CommonWebModalSheet(
      child: SizedBox(
        width: 500,
        child: _showOtpView ? _buildOtpView() : _buildPhoneInputView(),
      ),
    );
  }

  Widget _buildPhoneInputView() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Text(
            'Enter your phone number!',
            style: appTextTheme.displayMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceMedium,
          PhoneNumberInput(phoneNumberController: _phoneNumberController),
          verticalSpaceRegular,
          Text(
            'By sharing the number, you consent to WhatsApp updates.',
            style: appTextTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
          ),
          verticalSpaceRegular,
          const Divider(
            color: AppColors.thirdColor,
          ),
          verticalSpaceRegular,
          _TermsAndConditions(
            onTermsTap: () =>
                UrlLauncherUtility.launchTermsOfService(context),
            onPrivacyTap: () =>
                UrlLauncherUtility.launchPrivacyPolicy(context),
          ),
          verticalSpaceRegular,
          SizedBox(
            width: double.infinity,
            child: _ProceedButton(
              onPressed: _sendOtp,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Please enter the',
              style: appTextTheme.displayMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
            Text(
              '6 digit code sent to',
              style: appTextTheme.displayMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
            verticalSpaceSmall,
            Text(
              '+91 ${_phoneNumber.substring(3)}',
              style: appTextTheme.displayMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        verticalSpaceRegular,
        _OtpInputField(
          controller: _otpController,
          onCompleted: (otp) => _verifyAndLogin(),
        ),
        verticalSpaceRegular,
        Divider(
          height: 2,
          color: Colors.grey.shade700,
        ),
        verticalSpaceSmall,
        OtpTimer(
          key: _timerKey,
          onResend: _resendOtp,
          onEditNumber: _goBackToPhoneInput,
        ),
        verticalSpaceRegular,
        const _TermsAndConditionsOtp(),
        verticalSpaceRegular,
        SizedBox(
          width: double.infinity,
          child: _ConfirmButton(
            onPressed: _verifyAndLogin,
          ),
        ),
      ],
    );
  }
}

class PhoneNumberInput extends StatelessWidget {
  PhoneNumberInput({required this.phoneNumberController, super.key});
  final TextEditingController phoneNumberController;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: Validators.validatePhoneNumber,
      controller: phoneNumberController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: 'Your phone number',
        hintStyle: const TextStyle(
          color: AppColors.thirdColor,
          fontSize: 16,
        ),
        prefixIcon: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.phone_outlined,
                  color: AppColors.thirdColor, size: 20),
              horizontalSpaceSmall,
              Text(
                '+91',
                style: appTextTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w400,
                  color: AppColors.greyColor2,
                ),
              ),
              horizontalSpaceSmall,
              Container(
                height: 20,
                width: 1,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}

class _OtpInputField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onCompleted;

  const _OtpInputField({
    required this.controller,
    this.onCompleted,
  });

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 60,
      height: 60,
      textStyle: appTextTheme.headlineMedium?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.thirdColor),
        borderRadius: BorderRadius.circular(12),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: AppColors.primary, width: 2),
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: Colors.red),
      ),
    );

    return Pinput(
      controller: controller,
      length: 6,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: focusedPinTheme,
      errorPinTheme: errorPinTheme,
      pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
      showCursor: true,
      onCompleted: onCompleted,
      hapticFeedbackType: HapticFeedbackType.lightImpact,
      separatorBuilder: (index) => const SizedBox(width: 12),
    );
  }
}

class _ProceedButton extends ConsumerWidget {
  final VoidCallback onPressed;

  const _ProceedButton({required this.onPressed});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(isLoadingProvider);

    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            )
          : Text(
              'Proceed',
              style: appTextTheme.displayMedium?.copyWith(
                color: AppColors.buttonTextColor,
              ),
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
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            )
          : Text(
              'Confirm',
              style: appTextTheme.displayMedium?.copyWith(
                color: AppColors.buttonTextColor,
              ),
            ),
    );
  }
}

class _TermsAndConditions extends StatelessWidget {
  final VoidCallback onTermsTap;
  final VoidCallback onPrivacyTap;

  const _TermsAndConditions({
    required this.onTermsTap,
    required this.onPrivacyTap,
  });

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
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = onTermsTap,
          ),
          const TextSpan(text: ', and '),
          TextSpan(
            text: 'Privacy Policy',
            style: appTextTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: Colors.grey.shade900,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()..onTap = onPrivacyTap,
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}

class _TermsAndConditionsOtp extends StatelessWidget {
  const _TermsAndConditionsOtp();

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
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => UrlLauncherUtility.launchTermsOfService(context),
          ),
          const TextSpan(text: ', and '),
          TextSpan(
            text: 'Privacy Policy',
            style: appTextTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: Colors.grey.shade900,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => UrlLauncherUtility.launchPrivacyPolicy(context),
          ),
          const TextSpan(text: '.'),
        ],
      ),
    );
  }
}
