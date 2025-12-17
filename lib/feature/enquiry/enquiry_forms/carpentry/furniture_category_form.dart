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

enum FurnitureCategory {
  kitchen,
  livingRoom,
  bedRoom,
  diningRoom,
  washroom,
  mandirRoom,
  entryWay,
  storeUtilityRoom,
  office,
  cafetaria,
  others;

  String get title => switch (this) {
        kitchen => 'Kitchen',
        livingRoom => 'Living room',
        bedRoom => 'Bed room',
        diningRoom => 'Dining room',
        washroom => 'Washroom',
        mandirRoom => 'Mandir room',
        entryWay => 'Entry way',
        storeUtilityRoom => 'Store/ Utility room',
        office => 'Office',
        cafetaria => 'Cafetaria',
        others => 'Others',
      };
}

class FurnitureCategorySelection {
  FurnitureCategorySelection({
    required this.furnitureCategory,
    required this.otherFurnitureCategory,
  });

  final FurnitureCategory furnitureCategory;
  final String otherFurnitureCategory;

  @override
  String toString() {
    return 'FurnitureCategorySelection(furnitureCategory: $furnitureCategory, otherFurnitureCategory: $otherFurnitureCategory)';
  }

  FurnitureCategorySelection copyWith({
    FurnitureCategory? furnitureCategory,
    String? otherFurnitureCategory,
  }) {
    return FurnitureCategorySelection(
      furnitureCategory: furnitureCategory ?? this.furnitureCategory,
      otherFurnitureCategory:
          otherFurnitureCategory ?? this.otherFurnitureCategory,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FurnitureCategorySelection &&
        other.furnitureCategory == furnitureCategory &&
        other.otherFurnitureCategory == otherFurnitureCategory;
  }

  @override
  int get hashCode =>
      furnitureCategory.hashCode ^ otherFurnitureCategory.hashCode;
}

class FurnitureCategoryForm extends HookWidget {
  const FurnitureCategoryForm({
    super.key,
    required this.selectedFurnitureCategory,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<FurnitureCategorySelection?> selectedFurnitureCategory;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherFurnitureCategoryController = useTextEditingController();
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
                  'Choose a furniture category',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceSmall,
                ...FurnitureCategory.values.map(
                  (e) {
                    final isSelected =
                        e == selectedFurnitureCategory.value?.furnitureCategory;
                    return e == FurnitureCategory.others
                        ? OthersOptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedFurnitureCategory.value =
                                FurnitureCategorySelection(
                              furnitureCategory: e,
                              otherFurnitureCategory: '',
                            ),
                            onChanged: (value) {
                              selectedFurnitureCategory.value =
                                  FurnitureCategorySelection(
                                furnitureCategory: e,
                                otherFurnitureCategory: value,
                              );
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter valid furniture category';
                              }
                              return null;
                            },
                            textEditingController:
                                otherFurnitureCategoryController,
                            hintText: 'Enter other furniture category',
                          )
                        : OptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedFurnitureCategory.value =
                                FurnitureCategorySelection(
                              furnitureCategory: e,
                              otherFurnitureCategory: '',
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
          onProceed: selectedFurnitureCategory.value == null
              ? null
              : () {
                  if (selectedFurnitureCategory.value?.furnitureCategory ==
                      FurnitureCategory.others) {
                    if (formKey.currentState!.validate() == false) {
                      return;
                    }
                    final trimmedFurnitureCategory =
                        otherFurnitureCategoryController.text.trim();
                    if (trimmedFurnitureCategory.isEmpty) {
                      context.showSnackbar(
                          'Please enter valid furniture category');
                      return;
                    }
                    selectedFurnitureCategory.value =
                        (selectedFurnitureCategory.value ??
                                FurnitureCategorySelection(
                                  furnitureCategory: FurnitureCategory.others,
                                  otherFurnitureCategory: '',
                                ))
                            .copyWith(
                      otherFurnitureCategory: trimmedFurnitureCategory,
                    );
                    otherFurnitureCategoryController.text = '';
                  }
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
