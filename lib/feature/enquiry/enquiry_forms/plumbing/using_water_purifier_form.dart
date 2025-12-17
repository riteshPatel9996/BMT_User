import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum UsingWaterPurifier {
  yes,
  no;

  String get title => switch (this) {
        yes => 'Yes',
        no => 'No',
      };
}

class UsingWaterPurifierForm extends StatelessWidget {
  const UsingWaterPurifierForm(
      {super.key,
      required this.totalSteps,
      required this.currentStep,
      required this.usingWaterPurifier,
      required this.onProceed});

  final int totalSteps;
  final int currentStep;
  final ValueNotifier<UsingWaterPurifier?> usingWaterPurifier;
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
                'Are you currently using a water purifier?',
                style: appTextTheme.bodyMedium?.copyWith(
                  fontSize: kIsWeb ? 24 : 24.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
                maxLines: 5,
              ),
              verticalSpaceRegular,
              ...UsingWaterPurifier.values.map((e) {
                return GestureDetector(
                  onTap: () {
                    usingWaterPurifier.value = e;
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: usingWaterPurifier.value == e
                          ? AppColors.secondary
                          : Colors.white,
                      border: Border.all(color: const Color(0xffCACACA)),
                    ),
                    child: Text(
                      e.title,
                      style: appTextTheme.bodyMedium?.copyWith(
                        fontSize: kIsWeb ? 16 : 16.sp,
                        fontWeight: FontWeight.w500,
                        color: usingWaterPurifier.value == e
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
          onProceed: usingWaterPurifier.value == null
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
