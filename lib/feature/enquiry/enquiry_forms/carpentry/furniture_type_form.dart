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

enum FurnitureType {
  sofa,
  centerTable,
  diningTable,
  diningChairs,
  ottoman,
  shoeRack,
  tvUnit,
  cabinet,
  bookshelf,
  studyTable,
  wardrobe,
  crockeryUnit,
  barTable,
  bed,
  officeFurniture,
  temple,
  decorativeWorks,
  modularWorks,
  others;

  String get title => switch (this) {
        sofa => 'Sofa',
        centerTable => 'Center table',
        diningTable => 'Dining table',
        diningChairs => 'Dining chairs',
        ottoman => 'Ottoman',
        shoeRack => 'Shoe rack',
        tvUnit => 'TV unit',
        cabinet => 'Cabinet',
        bookshelf => 'Bookshelf',
        studyTable => 'Study table',
        wardrobe => 'Wardrobe',
        crockeryUnit => 'Crockery unit',
        barTable => 'Bar table',
        bed => 'Bed',
        officeFurniture => 'Office furniture',
        temple => 'Temple',
        decorativeWorks => 'Decorative works',
        modularWorks => 'Modular works',
        others => 'Others',
      };
}

class FurnitureTypeSelection {
  FurnitureTypeSelection({
    required this.furnitureTypes,
    required this.otherFurnitureType,
  });

  final List<FurnitureType> furnitureTypes;
  final String otherFurnitureType;

  @override
  String toString() {
    return 'FurnitureTypeSelection(furnitureTypes: $furnitureTypes, otherFurnitureType: $otherFurnitureType)';
  }

  FurnitureTypeSelection copyWith({
    List<FurnitureType>? furnitureTypes,
    String? otherFurnitureType,
  }) {
    return FurnitureTypeSelection(
      furnitureTypes: furnitureTypes ?? this.furnitureTypes,
      otherFurnitureType: otherFurnitureType ?? this.otherFurnitureType,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is FurnitureTypeSelection &&
        other.furnitureTypes == furnitureTypes &&
        other.otherFurnitureType == otherFurnitureType;
  }

  @override
  int get hashCode => furnitureTypes.hashCode ^ otherFurnitureType.hashCode;
}

class FurnitureTypeForm extends HookWidget {
  const FurnitureTypeForm({
    super.key,
    required this.selectedFurnitureType,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<FurnitureTypeSelection?> selectedFurnitureType;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherFurnitureTypeController = useTextEditingController();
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
                ...FurnitureType.values.map(
                  (e) {
                    final isSelected = selectedFurnitureType
                            .value?.furnitureTypes
                            .contains(e) ??
                        false;
                    return e == FurnitureType.others
                        ? OthersOptionSelectionTile.multiSelect(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () {
                              final currentFurnitureTypes =
                                  List<FurnitureType>.from(selectedFurnitureType
                                          .value?.furnitureTypes ??
                                      []);
                              if (currentFurnitureTypes.contains(e)) {
                                currentFurnitureTypes.remove(e);
                              } else {
                                currentFurnitureTypes.add(e);
                              }
                              selectedFurnitureType.value =
                                  FurnitureTypeSelection(
                                furnitureTypes: currentFurnitureTypes,
                                otherFurnitureType: '',
                              );
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter valid furniture type';
                              }
                              return null;
                            },
                            onChanged: (value) {
                              selectedFurnitureType.value =
                                  FurnitureTypeSelection(
                                furnitureTypes: selectedFurnitureType
                                        .value?.furnitureTypes ??
                                    [],
                                otherFurnitureType: value,
                              );
                            },
                            textEditingController: otherFurnitureTypeController,
                            hintText: 'Enter other furniture type',
                          )
                        : OptionSelectionTile.multiSelect(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () {
                              final currentFurnitureTypes =
                                  List<FurnitureType>.from(selectedFurnitureType
                                          .value?.furnitureTypes ??
                                      []);
                              if (currentFurnitureTypes.contains(e)) {
                                currentFurnitureTypes.remove(e);
                              } else {
                                currentFurnitureTypes.add(e);
                              }
                              selectedFurnitureType.value =
                                  FurnitureTypeSelection(
                                furnitureTypes: currentFurnitureTypes,
                                otherFurnitureType: '',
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
          onProceed: selectedFurnitureType.value == null
              ? null
              : () {
                  if (selectedFurnitureType.value?.furnitureTypes
                          .contains(FurnitureType.others) ??
                      false) {
                    if (formKey.currentState!.validate() == false) {
                      return;
                    }
                    final trimmedFurnitureType =
                        otherFurnitureTypeController.text.trim();
                    if (trimmedFurnitureType.isEmpty) {
                      context.showSnackbar(
                          'Please enter valid other furniture type');
                      return;
                    } else {
                      selectedFurnitureType.value =
                          (selectedFurnitureType.value ??
                                  FurnitureTypeSelection(
                                    furnitureTypes: [
                                      ...(selectedFurnitureType
                                              .value?.furnitureTypes ??
                                          []),
                                      FurnitureType.others
                                    ],
                                    otherFurnitureType: '',
                                  ))
                              .copyWith(
                        otherFurnitureType: trimmedFurnitureType,
                      );
                    }

                    otherFurnitureTypeController.text = '';
                  }
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
