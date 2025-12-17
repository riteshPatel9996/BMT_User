import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum NumberOfPeople {
  twentyToThirty,
  thirtyToFifty,
  fortyTo50,
  moreThan50;

  String get title => switch (this) {
        twentyToThirty => '20-30',
        thirtyToFifty => '30-50',
        fortyTo50 => '40-50',
        moreThan50 => 'More than 50',
      };
}

class NumberOfPeopleSelection {
  NumberOfPeopleSelection({
    required this.numberOfPeople,
    required this.otherNumberOfPeople,
  });

  final NumberOfPeople numberOfPeople;
  final String otherNumberOfPeople;

  @override
  String toString() {
    return 'NumberOfPeopleSelection(numberOfPeople: $numberOfPeople, otherNumberOfPeople: $otherNumberOfPeople)';
  }

  NumberOfPeopleSelection copyWith({
    NumberOfPeople? numberOfPeople,
    String? otherNumberOfPeople,
  }) {
    return NumberOfPeopleSelection(
      numberOfPeople: numberOfPeople ?? this.numberOfPeople,
      otherNumberOfPeople: otherNumberOfPeople ?? this.otherNumberOfPeople,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NumberOfPeopleSelection &&
        other.numberOfPeople == numberOfPeople &&
        other.otherNumberOfPeople == otherNumberOfPeople;
  }

  @override
  int get hashCode => numberOfPeople.hashCode ^ otherNumberOfPeople.hashCode;
}

class NumberOfPeopleForm extends HookWidget {
  const NumberOfPeopleForm({
    super.key,
    required this.selectedNumberOfPeople,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<NumberOfPeopleSelection?> selectedNumberOfPeople;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherNumberOfPeopleController = useTextEditingController();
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
                  'Let us know the number of people',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceSmall,
                ...NumberOfPeople.values.map(
                  (e) {
                    final isSelected =
                        e == selectedNumberOfPeople.value?.numberOfPeople;
                    return e == NumberOfPeople.moreThan50
                        ? OthersOptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedNumberOfPeople.value =
                                NumberOfPeopleSelection(
                              numberOfPeople: e,
                              otherNumberOfPeople: '',
                            ),
                            onChanged: (value) {
                              selectedNumberOfPeople.value =
                                  NumberOfPeopleSelection(
                                numberOfPeople: e,
                                otherNumberOfPeople: value,
                              );
                            },
                            textEditingController:
                                otherNumberOfPeopleController,
                            hintText: 'Enter number of people',
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter number of people';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Please enter valid number of people';
                              }

                              if (int.tryParse(value)! < 1) {
                                return 'Please enter valid number of people';
                              }
                              return null;
                            },
                          )
                        : OptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedNumberOfPeople.value =
                                NumberOfPeopleSelection(
                              numberOfPeople: e,
                              otherNumberOfPeople: '',
                            ),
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
          onProceed: selectedNumberOfPeople.value == null
              ? null
              : () {
                  if (selectedNumberOfPeople.value?.numberOfPeople ==
                      NumberOfPeople.moreThan50) {
                    if (formKey.currentState!.validate() == false) {
                      return;
                    }

                    selectedNumberOfPeople.value =
                        (selectedNumberOfPeople.value ??
                                NumberOfPeopleSelection(
                                  numberOfPeople: NumberOfPeople.moreThan50,
                                  otherNumberOfPeople: '',
                                ))
                            .copyWith(
                      otherNumberOfPeople: otherNumberOfPeopleController.text,
                    );
                    otherNumberOfPeopleController.text = '';
                  }
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
