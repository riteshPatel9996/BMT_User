import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum ControlAndAutomateActivities {
  lightingAndScene,
  safetyAndSecurity,
  curtainAndAppliances,
  hvac,
  homeTheatreAndTv;

  String get title => switch (this) {
        lightingAndScene => 'Lighting & Scene',
        safetyAndSecurity => 'Safety & Security',
        curtainAndAppliances => 'Curtain & Appliances',
        hvac => 'HVAC',
        homeTheatreAndTv => 'Home Theatre & TV',
      };
}

class ControlAndAutomateActivitiesForm extends HookWidget {
  const ControlAndAutomateActivitiesForm({
    super.key,
    required this.selectedControlAndAutomateActivities,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<List<ControlAndAutomateActivities>>
      selectedControlAndAutomateActivities;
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
                'You want to control and automate which activities?',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              ...ControlAndAutomateActivities.values.map(
                (e) {
                  final isSelected =
                      selectedControlAndAutomateActivities.value.contains(e);
                  return OptionSelectionTile.multiSelect(
                    title: e.title,
                    isSelected: isSelected,
                    value: e,
                    onTap: () {
                      if (selectedControlAndAutomateActivities.value
                          .contains(e)) {
                        selectedControlAndAutomateActivities.value =
                            selectedControlAndAutomateActivities.value
                                .where((element) => element != e)
                                .toList();
                      } else {
                        selectedControlAndAutomateActivities.value = [
                          ...selectedControlAndAutomateActivities.value,
                          e
                        ];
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
          onProceed: selectedControlAndAutomateActivities.value.isEmpty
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
