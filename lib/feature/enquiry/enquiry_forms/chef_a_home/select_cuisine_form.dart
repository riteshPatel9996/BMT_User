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

enum Cuisine {
  northIndian,
  chinese,
  italian,
  american,
  continental,
  thai,
  mexican,
  southIndian,
  liveBarbeque,
  upvasKaKhana,
  others;

  String get title => switch (this) {
        northIndian => 'North Indian',
        chinese => 'Chinese',
        italian => 'Italian',
        american => 'American',
        continental => 'Continental',
        thai => 'Thai',
        mexican => 'Mexican',
        southIndian => 'South Indian',
        liveBarbeque => 'Live Barbeque',
        upvasKaKhana => 'Upvas Ka Khana',
        others => 'Others',
      };
}

class CuisineSelection {
  CuisineSelection({
    required this.cuisines,
    required this.otherCuisine,
  });

  final List<Cuisine> cuisines;
  final String otherCuisine;

  @override
  String toString() {
    return 'CuisineSelection(cuisines: $cuisines, otherCuisine: $otherCuisine)';
  }

  CuisineSelection copyWith({
    List<Cuisine>? cuisines,
    String? otherCuisine,
  }) {
    return CuisineSelection(
      cuisines: cuisines ?? this.cuisines,
      otherCuisine: otherCuisine ?? this.otherCuisine,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CuisineSelection &&
        other.cuisines == cuisines &&
        other.otherCuisine == otherCuisine;
  }

  @override
  int get hashCode => cuisines.hashCode ^ otherCuisine.hashCode;
}

class SelectCuisineForm extends HookWidget {
  const SelectCuisineForm({
    super.key,
    required this.selectedCuisine,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<CuisineSelection?> selectedCuisine;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherCuisineController = useTextEditingController();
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
                  'Select cuisine',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceSmall,
                ...Cuisine.values.map(
                  (e) {
                    final isSelected =
                        selectedCuisine.value?.cuisines.contains(e) ?? false;
                    return e == Cuisine.others
                        ? OthersOptionSelectionTile.multiSelect(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () {
                              final currentCuisines = List<Cuisine>.from(
                                  selectedCuisine.value?.cuisines ?? []);
                              if (currentCuisines.contains(e)) {
                                currentCuisines.remove(e);
                              } else {
                                currentCuisines.add(e);
                              }
                              selectedCuisine.value = CuisineSelection(
                                cuisines: currentCuisines,
                                otherCuisine: '',
                              );
                            },
                            onChanged: (value) {
                              selectedCuisine.value = CuisineSelection(
                                cuisines: selectedCuisine.value?.cuisines ?? [],
                                otherCuisine: value,
                              );
                            },
                            textEditingController: otherCuisineController,
                            hintText: 'Enter other cuisine',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter valid cuisine';
                              }
                              return null;
                            },
                          )
                        : OptionSelectionTile.multiSelect(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () {
                              final currentCuisines = List<Cuisine>.from(
                                  selectedCuisine.value?.cuisines ?? []);
                              if (currentCuisines.contains(e)) {
                                currentCuisines.remove(e);
                              } else {
                                currentCuisines.add(e);
                              }
                              selectedCuisine.value = CuisineSelection(
                                cuisines: currentCuisines,
                                otherCuisine: '',
                              );
                            },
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
          onProceed: selectedCuisine.value == null
              ? null
              : () {
                  if (selectedCuisine.value?.cuisines
                          .contains(Cuisine.others) ??
                      false) {
                    if (formKey.currentState!.validate() == false) {
                      return;
                    }
                    final trimmedCuisine = otherCuisineController.text.trim();
                    if (trimmedCuisine.isEmpty) {
                      context.showSnackbar('Please enter valid other cuisine');
                      return;
                    } else {
                      selectedCuisine.value = (selectedCuisine.value ??
                              CuisineSelection(
                                cuisines: [
                                  ...(selectedCuisine.value?.cuisines ?? []),
                                  Cuisine.others
                                ],
                                otherCuisine: '',
                              ))
                          .copyWith(
                        otherCuisine: trimmedCuisine,
                      );
                    }

                    otherCuisineController.text = '';
                  }
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
