import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum MealType {
  breakfast,
  lunch,
  snacks,
  dinner;

  String get title => switch (this) {
        breakfast => 'Breakfast (Morning)',
        lunch => 'Lunch (Afternoon)',
        snacks => 'Snacks/ HI-Tea (Evening)',
        dinner => 'Dinner (Night)',
      };
}

class MealTypeForm extends HookWidget {
  const MealTypeForm({
    super.key,
    required this.selectedMealType,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<List<MealType>> selectedMealType;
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
                'Select meal type',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              ...MealType.values.map(
                (e) {
                  final isSelected = selectedMealType.value.contains(e);
                  return OptionSelectionTile.multiSelect(
                    title: e.title,
                    isSelected: isSelected,
                    value: e,
                    onTap: () {
                      final currentMealTypes =
                          List<MealType>.from(selectedMealType.value);
                      if (currentMealTypes.contains(e)) {
                        currentMealTypes.remove(e);
                      } else {
                        currentMealTypes.add(e);
                      }
                      selectedMealType.value = currentMealTypes;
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
          onProceed: selectedMealType.value.isEmpty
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
