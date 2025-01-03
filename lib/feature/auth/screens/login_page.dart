import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/is_loading_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/validation%20copy/validation.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/user/repository/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';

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
                const _TermsAndConditions(),
                verticalSpaceRegular,
                _ProceedButton(onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    context.router.push(OtpVerificationRoute(
                        phoneNumber:
                            "+91${_phoneNumberController.text.trim()}"));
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter Your',
          style: appTextTheme.titleLarge,
        ),
        Text(
          'phone number!',
          style: appTextTheme.titleLarge,
        ),
      ],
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
          const Icon(Icons.phone_outlined, color: AppColors.greyColor),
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
            color: AppColors.greyColor,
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

class _ProceedButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _ProceedButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      child: Text(
        'Proceed',
        style: appTextTheme.bodyMedium,
      ),
    );
  }
}
