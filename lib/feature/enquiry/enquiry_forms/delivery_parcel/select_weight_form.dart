import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum ParcelSize {
  small,
  big,
  all,
}

enum WeightOption {
  upto1kg,
  upto5kg,
  upto10kg,
  upto15Kg,
  upto20kg,
  upto500Kg,
  upto750Kg,
  upto1000Kg,
  others;

  static List<WeightOption> options(ParcelSize parcelType) {
    switch (parcelType) {
      case ParcelSize.small:
        return [upto1kg, upto5kg, upto10kg, upto15Kg, upto20kg];
      case ParcelSize.big:
        return [upto500Kg, upto750Kg, upto1000Kg];
      case ParcelSize.all:
        return [upto1kg, upto5kg, upto10kg, upto15Kg, upto20kg, others];
    }
  }
}

class WeightOptionSelection {
  final WeightOption weightOption;
  final String? otherWeight;

  WeightOptionSelection({
    required this.weightOption,
    this.otherWeight,
  });
}

extension WeightOptionExtension on WeightOption {
  String get label {
    switch (this) {
      case WeightOption.upto1kg:
        return 'Upto 1kg';
      case WeightOption.upto5kg:
        return 'Upto 5kgs';
      case WeightOption.upto10kg:
        return 'Upto 10kgs';
      case WeightOption.upto15Kg:
        return 'Upto 15kgs';
      case WeightOption.upto20kg:
        return 'Upto 20kgs';
      case WeightOption.upto500Kg:
        return 'Upto 500kgs';
      case WeightOption.upto750Kg:
        return 'Upto 750kgs';
      case WeightOption.upto1000Kg:
        return 'Upto 1000kgs';
      case WeightOption.others:
        return 'Others';
    }
  }
}

class SelectWeightForm extends HookWidget {
  const SelectWeightForm({
    super.key,
    required this.onWeightSelected,
    required this.parcelSize,
    required this.selectedWeight,
    required this.currentStep,
    required this.totalSteps,
    required this.onProceed,
  });

  final Function(WeightOptionSelection) onWeightSelected;
  final ParcelSize parcelSize;
  final WeightOptionSelection? selectedWeight;
  final int currentStep;
  final int totalSteps;
  final Function() onProceed;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherWeightController = useTextEditingController();
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xfff2f2f2).withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select weight',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceSmall,
                ...WeightOption.options(parcelSize).map(
                  (e) {
                    final isSelected = e == selectedWeight?.weightOption;
                    return e == WeightOption.others
                        ? OthersOptionSelectionTile(
                            title: e.label,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => onWeightSelected(WeightOptionSelection(
                              weightOption: e,
                              otherWeight: '',
                            )),
                            onChanged: (value) {
                              onWeightSelected(WeightOptionSelection(
                                weightOption: e,
                                otherWeight: value,
                              ));
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter valid weight';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Please enter valid weight';
                              }
                              if (double.tryParse(value)! < 0) {
                                return 'Please enter valid weight';
                              }
                              return null;
                            },
                            textEditingController: otherWeightController,
                            hintText: 'Enter other weight',
                            keyboardType: TextInputType.number,
                          )
                        : OptionSelectionTile(
                            title: e.label,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => onWeightSelected(WeightOptionSelection(
                              weightOption: e,
                              otherWeight: '',
                            )),
                          );
                  },
                ),
              ],
            ),
          ),
        ),
        verticalSpaceRegular,
        EnquiryFormFooter(
          totalSteps: totalSteps,
          currentStep: currentStep,
          onProceed: selectedWeight?.weightOption == null
              ? null
              : () {
                  if (selectedWeight?.weightOption == WeightOption.others) {
                    final isValid = formKey.currentState!.validate();
                    if (isValid) {
                      final parsedWeight =
                          double.tryParse(otherWeightController.text.trim());
                      if (parsedWeight == null) {
                        context.showSnackbar('Please enter valid weight');
                        return;
                      }
                      onWeightSelected(
                        WeightOptionSelection(
                          weightOption: selectedWeight?.weightOption ??
                              WeightOption.others,
                          otherWeight: parsedWeight.toString(),
                        ),
                      );
                    } else {
                      return;
                    }
                  }

                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
