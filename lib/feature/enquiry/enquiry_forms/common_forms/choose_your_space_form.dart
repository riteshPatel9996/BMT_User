import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

enum SpaceChoice {
  apartment,
  independentHouseBungalow,
  officeEnterprisePremises,
  store,
  others;

  String get title => switch (this) {
        apartment => 'Apartment',
        independentHouseBungalow => 'Independent House/Bungalow',
        officeEnterprisePremises => 'Office/Enterprise Premises',
        store => 'Store',
        others => 'Others',
      };
}

class ChooseYourSpaceSelection {
  ChooseYourSpaceSelection({
    required this.spaceChoice,
    required this.otherSpaceChoice,
  });

  final SpaceChoice spaceChoice;
  final String otherSpaceChoice;

  @override
  String toString() {
    return 'ChooseYourSpaceSelection(spaceChoice: $spaceChoice, otherSpaceChoice: $otherSpaceChoice)';
  }

  ChooseYourSpaceSelection copyWith({
    SpaceChoice? spaceChoice,
    String? otherSpaceChoice,
  }) {
    return ChooseYourSpaceSelection(
      spaceChoice: spaceChoice ?? this.spaceChoice,
      otherSpaceChoice: otherSpaceChoice ?? this.otherSpaceChoice,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChooseYourSpaceSelection &&
        other.spaceChoice == spaceChoice &&
        other.otherSpaceChoice == otherSpaceChoice;
  }

  @override
  int get hashCode => spaceChoice.hashCode ^ otherSpaceChoice.hashCode;
}

class ChooseYourSpaceForm extends HookWidget {
  const ChooseYourSpaceForm({
    super.key,
    required this.selectedSpaceChoice,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<ChooseYourSpaceSelection?> selectedSpaceChoice;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherSpaceChoiceController = useTextEditingController();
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
                  'Choose your space',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceSmall,
                ...SpaceChoice.values.map(
                  (e) {
                    final isSelected =
                        selectedSpaceChoice.value?.spaceChoice == e;
                    return e == SpaceChoice.others
                        ? OthersOptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedSpaceChoice.value =
                                ChooseYourSpaceSelection(
                              spaceChoice: e,
                              otherSpaceChoice: '',
                            ),
                            textEditingController: otherSpaceChoiceController,
                            hintText: 'Enter other space choice',
                            onChanged: (value) => selectedSpaceChoice.value =
                                ChooseYourSpaceSelection(
                              spaceChoice: e,
                              otherSpaceChoice: value,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter valid space choice';
                              }
                              return null;
                            },
                          )
                        : OptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedSpaceChoice.value =
                                ChooseYourSpaceSelection(
                                    spaceChoice: e, otherSpaceChoice: ''),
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
          onProceed: selectedSpaceChoice.value?.spaceChoice == null
              ? null
              : () {
                  if (selectedSpaceChoice.value?.spaceChoice ==
                      SpaceChoice.others) {
                    if (formKey.currentState!.validate() == false) {
                      return;
                    }
                    selectedSpaceChoice.value = ChooseYourSpaceSelection(
                      spaceChoice: SpaceChoice.others,
                      otherSpaceChoice: otherSpaceChoiceController.text,
                    );
                  }
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
