import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum ParcelType {
  document,
  food,
  clothes,
  groceries,
  flowers,
  cake,
  others;
}

extension ParcelTypeExtension on ParcelType {
  String get label => switch (this) {
        ParcelType.document => 'Document',
        ParcelType.food => 'Food',
        ParcelType.clothes => 'Clothes',
        ParcelType.groceries => 'Groceries',
        ParcelType.flowers => 'Flowers',
        ParcelType.cake => 'Cake',
        ParcelType.others => 'Others',
      };
}

class ParcelTypeSelection {
  final ParcelType parcelType;
  final String? customParcelType;
  final bool needABag;
  final bool isParcelOversized;

  ParcelTypeSelection({
    required this.parcelType,
    this.customParcelType,
    this.needABag = false,
    this.isParcelOversized = false,
  });

  ParcelTypeSelection copyWith({
    ParcelType? parcelType,
    String? customParcelType,
    bool? needABag,
    bool? isParcelOversized,
  }) =>
      ParcelTypeSelection(
        parcelType: parcelType ?? this.parcelType,
        customParcelType: customParcelType ?? this.customParcelType,
        needABag: needABag ?? this.needABag,
        isParcelOversized: isParcelOversized ?? this.isParcelOversized,
      );

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ParcelTypeSelection &&
        other.parcelType == parcelType &&
        other.needABag == needABag &&
        other.isParcelOversized == isParcelOversized &&
        (other.customParcelType ?? '') == (customParcelType ?? '');
  }

  @override
  int get hashCode =>
      parcelType.hashCode ^
      customParcelType.hashCode ^
      needABag.hashCode ^
      isParcelOversized.hashCode;
}

class ParcelTypeForm extends HookWidget {
  const ParcelTypeForm({
    super.key,
    required this.selectedParcelType,
    required this.onParcelTypeSelected,
    required this.onProceed,
    required this.currentStep,
    required this.totalSteps,
  });

  final ParcelTypeSelection? selectedParcelType;
  final Function(ParcelTypeSelection) onParcelTypeSelected;
  final Function() onProceed;
  final int currentStep;
  final int totalSteps;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherParcelTypeController = useTextEditingController();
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
                  'Parcel type',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                const SizedBox(height: 16),
                ...ParcelType.values.map((e) {
                  final isSelected = e == selectedParcelType?.parcelType;
                  return e == ParcelType.others
                      ? OthersOptionSelectionTile(
                          title: e.label,
                          hintText: 'Enter parcel type',
                          textEditingController: otherParcelTypeController,
                          onTap: () {
                            onParcelTypeSelected(
                              (selectedParcelType ??
                                      ParcelTypeSelection(parcelType: e))
                                  .copyWith(
                                parcelType: e,
                              ),
                            );
                          },
                          onChanged: (value) => onParcelTypeSelected(
                            (selectedParcelType ??
                                    ParcelTypeSelection(parcelType: e))
                                .copyWith(
                              customParcelType: value,
                              parcelType: ParcelType.others,
                            ),
                          ),
                          isSelected: isSelected,
                          value: e,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter parcel type';
                            }
                            return null;
                          },
                        )
                      : OptionSelectionTile(
                          title: e.label,
                          onTap: () {
                            onParcelTypeSelected(
                              (selectedParcelType ??
                                      ParcelTypeSelection(parcelType: e))
                                  .copyWith(
                                parcelType: e,
                              ),
                            );
                          },
                          isSelected: isSelected,
                          value: e);
                }),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => onParcelTypeSelected(
                    (selectedParcelType ??
                            ParcelTypeSelection(parcelType: ParcelType.others))
                        .copyWith(
                      isParcelOversized:
                          !(selectedParcelType?.isParcelOversized ?? false),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          SvgPaths.checkTaskAlt,
                          height: 22,
                          width: 22,
                          colorFilter: ColorFilter.mode(
                            (selectedParcelType?.isParcelOversized ?? false)
                                ? AppColors.orangeColor
                                : AppColors.greyColor2,
                            BlendMode.srcIn,
                          ),
                        ),
                        horizontalSpaceLessThenRegular,
                        const Expanded(
                          child: Text('Parcel is oversized'),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => onParcelTypeSelected(
                    (selectedParcelType ??
                            ParcelTypeSelection(parcelType: ParcelType.others))
                        .copyWith(
                      needABag: !(selectedParcelType?.needABag ?? false),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          SvgPaths.checkTaskAlt,
                          height: 22,
                          width: 22,
                          colorFilter: ColorFilter.mode(
                            (selectedParcelType?.needABag ?? false)
                                ? AppColors.orangeColor
                                : AppColors.greyColor2,
                            BlendMode.srcIn,
                          ),
                        ),
                        horizontalSpaceLessThenRegular,
                        const Expanded(
                          child: Text('Need a delivery partner with a bag'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        verticalSpaceRegular,
        EnquiryFormFooter(
          totalSteps: totalSteps,
          currentStep: currentStep,
          onProceed: selectedParcelType?.parcelType == null
              ? null
              : () {
                  if (selectedParcelType?.parcelType == ParcelType.others) {
                    if (formKey.currentState!.validate() == false) {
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
