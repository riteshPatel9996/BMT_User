import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/validation%20copy/validation.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneNumberController.dispose();
    super.dispose();
  }

  void _handleProceed() {
    if (_formKey.currentState!.validate()) {
      final phoneNumber = "+91${_phoneNumberController.text.trim()}";
      widget.onProceed?.call(phoneNumber);
      Navigator.of(context).pop(phoneNumber);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonWebModalSheet(
      child: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Text(
                    'Login/Sign up',
                    style: appTextTheme.displayMedium
                        ?.copyWith(color: AppColors.primary),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('For your business? Sign in here',
                        style: appTextTheme.displaySmall),
                  ),
                ],
              ),
              verticalSpaceMedium,

              _PhoneNumberInput(phoneNumberController: _phoneNumberController),
              // Phone number input
              verticalSpaceRegular,

              // WhatsApp consent
              const _WhatsAppConsent(),
              verticalSpaceRegular,
              const Divider(
                color: AppColors.thirdColor,
              ),
              verticalSpaceRegular,

              // Proceed button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleProceed,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Proceed',
                    style: appTextTheme.displayMedium?.copyWith(
                      color: AppColors.buttonTextColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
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
      decoration: const InputDecoration(
        hintText: 'Your phone number',
        hintStyle: TextStyle(
          color: AppColors.thirdColor,
          fontSize: 16,
        ),
        prefixIcon: _PhoneInputPrefix(),
        prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
      ),
    );
  }
}

class _WhatsAppConsent extends StatelessWidget {
  const _WhatsAppConsent();

  @override
  Widget build(BuildContext context) {
    return Text(
      'By signing up, you agree to get updates through WhatsApp.',
      style: appTextTheme.headlineSmall?.copyWith(color: AppColors.secondary),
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
          fontSize: 12,
          color: Colors.grey.shade600,
        ),
        children: [
          const TextSpan(text: 'By signing up, you agree to our '),
          TextSpan(
            text: 'Terms of Service',
            style: appTextTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: AppColors.primary,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                // Handle Terms of Service tap
              },
          ),
          const TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy',
            style: appTextTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: AppColors.primary,
              decoration: TextDecoration.underline,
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
