import 'package:bookmytask/feature/auth/widgets/otp_input_field.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/symmetric_padding.dart';
import '../../auth/screens/otp_verification_page.dart';

class VerifyModalSheet extends StatelessWidget {
  VerifyModalSheet({super.key});
  final TextEditingController controller = TextEditingController();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (BuildContext context) =>  VerifyModalSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SymmetricPadding(
        horizontal: 16,
        vertical: 24,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Verify",
              style: appTextTheme.titleMedium,
            ),
            verticalSpaceRegular,
            Text(
              "We have sent you a 4 digit code on +91 9283929484",
              style: appTextTheme.displaySmall?.copyWith(color: const Color(0xff6A6A6A)),
            ),
            verticalSpaceMedium,
            OtpInputField(controller: controller),
            verticalSpaceMedium,
            const Divider(
              color: Color(0xffCACACA),
            ),
            verticalSpaceMedium,
            Text(
              "00:32",
              style: appTextTheme.displaySmall?.copyWith(color: const Color(0xffCACACA)),
            ),
            verticalSpaceMedium,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: Text(
                  'Confirm',
                  style: appTextTheme.bodyMedium,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            verticalSpaceSmall
          ],
        ),
      ),
    );
  }
} 