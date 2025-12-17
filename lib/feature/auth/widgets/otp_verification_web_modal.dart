import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinput/pinput.dart';

class OtpVerificationWebModal extends ConsumerStatefulWidget {
  final String phoneNumber;
  final Function(String otp)? onConfirm;
  final VoidCallback? onEditNumber;

  const OtpVerificationWebModal({
    super.key,
    required this.phoneNumber,
    this.onConfirm,
    this.onEditNumber,
  });

  @override
  ConsumerState<OtpVerificationWebModal> createState() =>
      _OtpVerificationWebModalState();
}

class _OtpVerificationWebModalState
    extends ConsumerState<OtpVerificationWebModal> {
  final TextEditingController _otpController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  void _handleConfirm() {
    if (_otpController.text.length == 4) {
      setState(() {
        _isLoading = true;
      });

      widget.onConfirm?.call(_otpController.text);

      // Simulate API call delay
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          Navigator.of(context).pop(_otpController.text);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CommonWebModalSheet(
      child: SizedBox(
        width: 450,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Verify',
              style: appTextTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w400,
              ),
            ),
            verticalSpaceSmall,

            // Description
            RichText(
              text: TextSpan(
                style: appTextTheme.headlineSmall?.copyWith(
                  color: AppColors.secondary,
                ),
                children: [
                  const TextSpan(text: 'We have sent you a 4 digit code on '),
                  TextSpan(
                    text: widget.phoneNumber,
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            verticalSpaceMedium,

            // OTP Input
            _buildOtpInput(),
            verticalSpaceRegular,
            const Divider(
              color: AppColors.thirdColor,
            ),
            verticalSpaceRegular,
            // Timer and Edit number
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '00:32',
                  style: appTextTheme.titleSmall?.copyWith(
                    color: AppColors.thirdColor,
                  ),
                ),
                TextButton(
                  onPressed: widget.onEditNumber,
                  child: Text(
                    'Edit number',
                    style: appTextTheme.titleSmall?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ],
            ),
            verticalSpaceMedium,

            // Confirm button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleConfirm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Confirm',
                        style: appTextTheme.displayMedium?.copyWith(
                          color: AppColors.buttonTextColor,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOtpInput() {
    final defaultPinTheme = PinTheme(
      width: 100,
      height: 64,
      textStyle: appTextTheme.headlineMedium?.copyWith(
        fontSize: kIsWeb ? 24 : 24.sp,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: Colors.white,
        border: Border.all(color: AppColors.primary),
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: Colors.white,
        border: Border.all(color: AppColors.primary),
      ),
    );

    return Center(
      child: Pinput(
        controller: _otpController,
        length: 4,
        defaultPinTheme: defaultPinTheme,
        focusedPinTheme: focusedPinTheme,
        submittedPinTheme: submittedPinTheme,
        pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
        showCursor: true,
        separatorBuilder: (index) => const SizedBox(width: 20),
        onCompleted: (pin) {
          _handleConfirm();
        },
        hapticFeedbackType: HapticFeedbackType.lightImpact,
      ),
    );
  }
}
