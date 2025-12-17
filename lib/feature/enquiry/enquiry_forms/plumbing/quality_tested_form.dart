import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum QualityTested {
  yes,
  no,
  notSure;

  String get title => switch (this) {
        yes => 'Yes',
        no => 'No',
        notSure => 'Not Sure',
      };
}

class QualityTestedForm extends StatelessWidget {
  const QualityTestedForm(
      {super.key,
      required this.totalSteps,
      required this.currentStep,
      required this.qualityTested,
      required this.onProceed});

  final int totalSteps;
  final int currentStep;
  final ValueNotifier<QualityTested?> qualityTested;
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
                'Have you got your water quality tested in the past?',
                style: appTextTheme.bodyMedium?.copyWith(
                  fontSize: kIsWeb ? 24 : 24.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primary,
                ),
                maxLines: 5,
              ),
              verticalSpaceRegular,
              ...QualityTested.values.map((e) {
                return GestureDetector(
                  onTap: () {
                    qualityTested.value = e;
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: qualityTested.value == e
                          ? AppColors.secondary
                          : Colors.white,
                      border: Border.all(color: const Color(0xffCACACA)),
                    ),
                    child: Text(
                      e.title,
                      style: appTextTheme.bodyMedium?.copyWith(
                        fontSize: kIsWeb ? 16 : 16.sp,
                        fontWeight: FontWeight.w500,
                        color: qualityTested.value == e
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
          onProceed: qualityTested.value == null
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
