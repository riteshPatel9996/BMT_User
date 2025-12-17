import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum FoodPreference {
  veg,
  nonVeg,
  jain,
  halfJain;

  String get title => switch (this) {
        veg => 'Veg',
        nonVeg => 'Non-Veg',
        jain => 'Jain',
        halfJain => 'Half Jain (Only no onion/ no garlic)',
      };
}

class FoodPreferenceForm extends HookWidget {
  const FoodPreferenceForm({
    super.key,
    required this.selectedFoodPreference,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<List<FoodPreference>> selectedFoodPreference;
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
                'Select your food preference',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              ...FoodPreference.values.map(
                (e) {
                  final isSelected = selectedFoodPreference.value.contains(e);
                  return OptionSelectionTile(
                    title: e.title,
                    isSelected: isSelected,
                    value: e,
                    onTap: () => selectedFoodPreference.value =
                        selectedFoodPreference.value.contains(e)
                            ? selectedFoodPreference.value
                                .where((element) => element != e)
                                .toList()
                            : [...selectedFoodPreference.value, e],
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
          onProceed: selectedFoodPreference.value.isEmpty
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
