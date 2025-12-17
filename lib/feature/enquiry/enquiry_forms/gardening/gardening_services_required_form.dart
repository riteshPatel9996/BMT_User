import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum GardeningServices {
  gardenDesignAndExecution,
  hardscapeDesignAndExecution,
  lightingConsultationAndExecution;

  String get title => switch (this) {
        gardenDesignAndExecution => 'Garden Design & Execution',
        hardscapeDesignAndExecution => 'Hardscape Design & Execution',
        lightingConsultationAndExecution => 'Lighting Consultation & Execution',
      };
}

class GardeningServicesRequiredForm extends StatelessWidget {
  const GardeningServicesRequiredForm({
    super.key,
    required this.selectedServicesRequired,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<List<GardeningServices>> selectedServicesRequired;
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
                'Select the services required',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              ...GardeningServices.values.map(
                (e) {
                  final isSelected = selectedServicesRequired.value.contains(e);
                  return OptionSelectionTile.multiSelect(
                    title: e.title,
                    isSelected: isSelected,
                    value: e,
                    onTap: () {
                      if (selectedServicesRequired.value.contains(e)) {
                        selectedServicesRequired.value =
                            selectedServicesRequired.value
                                .where((element) => element != e)
                                .toList();
                      } else {
                        selectedServicesRequired.value = [
                          ...selectedServicesRequired.value,
                          e,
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
          onProceed: selectedServicesRequired.value.isEmpty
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
