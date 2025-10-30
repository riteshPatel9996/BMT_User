import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/validation%20copy/validation.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/feature/auth/repository/auth_repository.dart';
import 'package:bookmytask/feature/entry/screens/dummy_login.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookmytask/core/utility/url_launcher_utility.dart';

@RoutePage()
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  @override
  void dispose() {
    _phoneNumberController.dispose();
    super.dispose();
  }

  final TextEditingController _phoneNumberController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  Future<void> _sendOtpAndNavigate() async {
    ref.read(isLoadingProvider.notifier).state = true;

    try {
      final phoneNumber = "+91${_phoneNumberController.text.trim()}";
      final result =
          await ref.read(authRepositoryProvider).signUpWithPhone(phoneNumber);

      result.fold(
        (failure) {
          ref.read(isLoadingProvider.notifier).state = false;
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message)),
          );
        },
        (success) {
          ref.read(isLoadingProvider.notifier).state = false;
          context.router.push(OtpVerificationRoute(phoneNumber: phoneNumber));
        },
      );
    } catch (e) {
      ref.read(isLoadingProvider.notifier).state = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An error occurred. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SymmetricPadding.horizontal(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                verticalSpaceMedium,
                const _HeaderText(),
                verticalSpaceMedium,
                _PhoneNumberInput(
                    phoneNumberController: _phoneNumberController),
                verticalSpaceSmall,
                const _WhatsAppConsent(),
                const Spacer(),
                _TermsAndConditions(
                  onTermsTap: () =>
                      UrlLauncherUtility.launchTermsOfService(context),
                  onPrivacyTap: () =>
                      UrlLauncherUtility.launchPrivacyPolicy(context),
                ),
                verticalSpaceRegular,
                _ProceedButton(onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    await _sendOtpAndNavigate();
                  }
                }),
                verticalSpaceRegular,
              ],
            ),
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
    return GestureDetector(
      onTap: () => _showLockScreen(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter your',
            style: appTextTheme.titleLarge,
          ),
          Text(
            'phone number!',
            style: appTextTheme.titleLarge,
          ),
        ],
      ),
    );
  }

  void _showLockScreen(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[600],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            const CircleAvatar(
              radius: 50,
              backgroundColor: Colors.grey,
              // Add your profile image here
            ),
            const SizedBox(height: 16),
            const Text(
              'HQ+ Locked',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Login with Biometric or PIN',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 30),
            _LockScreenButton(
              icon: Icons.lock,
              text: 'Login with PIN',
              onTap: () {
                // Handle PIN login
              },
            ),
            const SizedBox(height: 16),
            _LockScreenButton(
              icon: Icons.fingerprint,
              text: 'Login with biometric',
              onTap: () {
                // Handle biometric login
              },
            ),
            TextButton(
              onPressed: () {
                // Handle logout
              },
              child: const Text(
                'Logout',
                style: TextStyle(
                  color: Colors.white,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _PhoneNumberInput extends StatelessWidget {
  const _PhoneNumberInput({required this.phoneNumberController});
  final TextEditingController phoneNumberController;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: Validators.validatePhoneNumber,
      controller: phoneNumberController,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: 'Enter mobile number',
        hintStyle: TextStyle(
          color: Colors.grey[400],
          fontSize: 16,
        ),
        prefixIcon: const _PhoneInputPrefix(),
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}

class _PhoneInputPrefix extends StatelessWidget {
  const _PhoneInputPrefix();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.phone_outlined, color: AppColors.thirdColor),
          horizontalSpaceRegular,
          Text(
            '+91',
            style: appTextTheme.bodySmall?.copyWith(
              color: Colors.grey[800],
            ),
          ),
          horizontalSpaceRegular,
          Container(
            height: 12,
            width: 2,
            color: AppColors.thirdColor,
          ),
        ],
      ),
    );
  }
}

class _WhatsAppConsent extends StatelessWidget {
  const _WhatsAppConsent();

  @override
  Widget build(BuildContext context) {
    return Text(
      'By sharing the number, you consent to WhatsApp updates.',
      style: appTextTheme.bodySmall?.copyWith(
        fontSize: 12,
        color: Colors.grey.shade700,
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
            ),
            recognizer: TapGestureRecognizer()..onTap = onTermsTap,
          ),
          const TextSpan(text: ', and '),
          TextSpan(
            text: 'Privacy Policy',
            style: appTextTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: Colors.grey.shade900,
            ),
            recognizer: TapGestureRecognizer()..onTap = onPrivacyTap,
          ),
          const TextSpan(text: '.'),
        ],
      ),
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
              style: appTextTheme.bodyMedium,
            ),
    );
  }
}

class _LockScreenButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _LockScreenButton({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            width: double.infinity,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: Colors.blue,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
