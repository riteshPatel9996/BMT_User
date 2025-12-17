import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum DemonstrationMode {
  inPerson,
  virtually;

  String get title => switch (this) {
        inPerson => 'In-Person',
        virtually => 'Virtually',
      };
}

class DemonstrationModeForm extends StatelessWidget {
  const DemonstrationModeForm(
      {super.key,
      required this.totalSteps,
      required this.currentStep,
      required this.demonstrationMode,
      required this.onProceed});

  final int totalSteps;
  final int currentStep;
  final ValueNotifier<DemonstrationMode?> demonstrationMode;
  final Function() onProceed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xfff2f2f2).withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Would you like to have the demonstration in-person or virtually?',
                style: appTextTheme.bodyMedium?.copyWith(
                  fontSize: kIsWeb ? 24 : 24.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
                maxLines: 5,
              ),
              verticalSpaceRegular,
              ...DemonstrationMode.values.map((e) {
                return GestureDetector(
                  onTap: () {
                    demonstrationMode.value = e;
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: demonstrationMode.value == e
                          ? AppColors.secondary
                          : Colors.white,
                      border: Border.all(color: const Color(0xffCACACA)),
                    ),
                    child: Text(
                      e.title,
                      style: appTextTheme.bodyMedium?.copyWith(
                        fontSize: kIsWeb ? 16 : 16.sp,
                        fontWeight: FontWeight.w500,
                        color: demonstrationMode.value == e
                            ? Colors.white
                            : AppColors.primary,
                      ),
                    ),
                  ),
                );
              })
            ],
          ),
        ),
        verticalSpaceRegular,
        EnquiryFormFooter(
          totalSteps: totalSteps,
          currentStep: currentStep,
          onProceed: demonstrationMode.value == null
              ? null
              : () {
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
