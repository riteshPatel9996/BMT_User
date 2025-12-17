import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum DedicatedTime {
  minimum,
  moderate,
  high;

  String get title => switch (this) {
        minimum => 'Minimum',
        moderate => 'Moderate',
        high => 'High',
      };
  String get subtitle => switch (this) {
        minimum => 'Low maintenance/ Evergreen garden',
        moderate => 'Regular maintenance/ Seasonal maintenance',
        high => 'Frequent care/ Exotic garden',
      };
}

class DedicatedTimeForm extends StatelessWidget {
  const DedicatedTimeForm(
      {super.key,
      required this.selectedDedicatedTime,
      required this.onProceed,
      required this.totalSteps,
      required this.currentStep});

  final ValueNotifier<DedicatedTime?> selectedDedicatedTime;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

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
                'How much time are you willing to dedicate for maintaining the Garden?',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              ...DedicatedTime.values.map(
                (e) {
                  final isSelected = e == selectedDedicatedTime.value;
                  return OptionSelectionTile(
                    title: e.title,
                    isSelected: isSelected,
                    value: e,
                    subtitle: e.subtitle,
                    onTap: () {
                      if (selectedDedicatedTime.value == e) {
                        selectedDedicatedTime.value = null;
                      } else {
                        selectedDedicatedTime.value = e;
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ),
        verticalSpaceRegular,
        EnquiryFormFooter(
          totalSteps: totalSteps,
          currentStep: currentStep,
          onProceed: selectedDedicatedTime.value == null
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
