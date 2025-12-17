import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum PropertyState {
  furnished,
  unfurnished;

  String get title => switch (this) {
        furnished => 'Furnished',
        unfurnished => 'Unfurnished',
      };
}

class PropertyStateForm extends HookWidget {
  const PropertyStateForm({
    super.key,
    required this.selectedPropertyState,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<PropertyState?> selectedPropertyState;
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
                'Property status',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              ...PropertyState.values.map(
                (e) {
                  final isSelected = selectedPropertyState.value == e;
                  return OptionSelectionTile(
                    title: e.title,
                    isSelected: isSelected,
                    value: e,
                    onTap: () {
                      selectedPropertyState.value = e;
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
          onProceed: selectedPropertyState.value == null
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
