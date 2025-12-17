import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum GreenscapeDescription {
  entertainingAndAestheticAppeal,
  recreationalAndRelaxingVibe,
  medicalAndUsefulPlants,
  hobbyAndSupport,
  specificThemes,
  specificColorPalette,
  highlightFeatures,
  seatingSpace;

  String get title => switch (this) {
        entertainingAndAestheticAppeal => 'Entertaining & Aesthetic Appeal',
        recreationalAndRelaxingVibe => 'Recreational & Relaxing Vibe',
        medicalAndUsefulPlants => 'Medical & Useful Plants',
        hobbyAndSupport => 'Hobby & Support',
        specificThemes => 'Specific theme like Japanese, Floral, etc.',
        specificColorPalette => 'Specific Color Palette',
        highlightFeatures => 'Highlight Features like walkway, waterbody, etc.',
        seatingSpace => 'Seating Space like bench, gazibo, etc.',
      };
}

class GreenscapeDescriptionForm extends StatelessWidget {
  const GreenscapeDescriptionForm(
      {super.key,
      required this.selectedGreenscapeDescription,
      required this.onProceed,
      required this.totalSteps,
      required this.currentStep});

  final ValueNotifier<List<GreenscapeDescription>>
      selectedGreenscapeDescription;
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
                'What best describes your dream Greenscape?',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              ...GreenscapeDescription.values.map(
                (e) {
                  final isSelected =
                      selectedGreenscapeDescription.value.contains(e);
                  return OptionSelectionTile.multiSelect(
                    title: e.title,
                    isSelected: isSelected,
                    value: e,
                    onTap: () {
                      final currentGreenscapeDescription =
                          List<GreenscapeDescription>.from(
                              selectedGreenscapeDescription.value);
                      if (currentGreenscapeDescription.contains(e)) {
                        currentGreenscapeDescription.remove(e);
                      } else {
                        currentGreenscapeDescription.add(e);
                      }
                      selectedGreenscapeDescription.value =
                          currentGreenscapeDescription;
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
          onProceed: selectedGreenscapeDescription.value.isEmpty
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
