import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum PremiseStatus {
  furnishedAndOccupied,
  underRenovation,
  planningToBuy;

  static List<PremiseStatus> get carpentry => [
        furnishedAndOccupied,
        underRenovation,
      ];

  static List<PremiseStatus> get electrical => [
        furnishedAndOccupied,
        underRenovation,
        planningToBuy,
      ];

  String get title => switch (this) {
        furnishedAndOccupied => 'Furnished and Occupied',
        underRenovation => 'Under Renovation',
        planningToBuy => 'Planning to Buy',
      };
}

class PremiseStatusForm extends HookWidget {
  const PremiseStatusForm({
    super.key,
    required this.selectedPremiseStatus,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
    required this.premiseStatuses,
    required this.title,
  });

  final ValueNotifier<PremiseStatus?> selectedPremiseStatus;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;
  final List<PremiseStatus> premiseStatuses;
  final String title;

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
                title,
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              ...premiseStatuses.map(
                (e) {
                  final isSelected = e == selectedPremiseStatus.value;
                  return OptionSelectionTile(
                    title: e.title,
                    isSelected: isSelected,
                    value: e,
                    onTap: () {
                      if (selectedPremiseStatus.value == e) {
                        selectedPremiseStatus.value = null;
                      } else {
                        selectedPremiseStatus.value = e;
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
          onProceed: selectedPremiseStatus.value == null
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
