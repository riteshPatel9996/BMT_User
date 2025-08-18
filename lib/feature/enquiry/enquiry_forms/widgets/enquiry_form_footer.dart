import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/stepper_progress_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class EnquiryFormFooter extends StatelessWidget {
  const EnquiryFormFooter({
    super.key,
    required this.totalSteps,
    required this.currentStep,
    required this.onProceed,
  });

  final int totalSteps;
  final int currentStep;
  final VoidCallback? onProceed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: StepperProgressWidget(
            totalSteps: totalSteps,
            currentStep: currentStep,
          ),
        ),
        verticalSpaceRegular,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onProceed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              'Proceed',
              style: appTextTheme.bodyMedium?.copyWith(
                color: Colors.white,
                fontSize: kIsWeb ? 24 : 18,
                fontWeight: kIsWeb ? FontWeight.w400 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
