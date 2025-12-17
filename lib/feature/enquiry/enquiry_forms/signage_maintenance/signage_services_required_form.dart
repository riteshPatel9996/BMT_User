import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum SignageServices {
  cleaning,
  electricalMaintenance,
  carpentryMaintenance,
  others;

  String get title => switch (this) {
        cleaning => 'Cleaning',
        electricalMaintenance => 'Electrical Maintenance',
        carpentryMaintenance => 'Carpentry Maintenance',
        others => 'Others',
      };
}

class SignageServicesRequiredSelection {
  SignageServicesRequiredSelection({
    required this.servicesRequiredTypes,
    required this.otherServicesRequiredType,
  });

  final List<SignageServices> servicesRequiredTypes;
  final String otherServicesRequiredType;

  @override
  String toString() {
    return 'SignageServicesRequiredSelection(servicesRequiredType: $servicesRequiredTypes, otherServicesRequiredType: $otherServicesRequiredType)';
  }

  SignageServicesRequiredSelection copyWith({
    List<SignageServices>? servicesRequiredType,
    String? otherServicesRequiredType,
  }) {
    return SignageServicesRequiredSelection(
      servicesRequiredTypes: servicesRequiredType ?? servicesRequiredTypes,
      otherServicesRequiredType:
          otherServicesRequiredType ?? this.otherServicesRequiredType,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SignageServicesRequiredSelection &&
        other.servicesRequiredTypes == servicesRequiredTypes &&
        other.otherServicesRequiredType == otherServicesRequiredType;
  }

  @override
  int get hashCode =>
      servicesRequiredTypes.hashCode ^ otherServicesRequiredType.hashCode;
}

class SignageServicesRequiredForm extends HookWidget {
  const SignageServicesRequiredForm({
    super.key,
    required this.selectedServicesRequired,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<SignageServicesRequiredSelection?>
      selectedServicesRequired;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherServicesRequiredTypeController = useTextEditingController();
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
                  'Services required',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceSmall,
                ...SignageServices.values.map(
                  (e) {
                    final isSelected = selectedServicesRequired
                            .value?.servicesRequiredTypes
                            .contains(e) ??
                        false;
                    return e == SignageServices.others
                        ? OthersOptionSelectionTile.multiSelect(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () {
                              final currentServicesRequiredTypes =
                                  List<SignageServices>.from(
                                      selectedServicesRequired
                                              .value?.servicesRequiredTypes ??
                                          []);
                              if (currentServicesRequiredTypes.contains(e)) {
                                currentServicesRequiredTypes.remove(e);
                              } else {
                                currentServicesRequiredTypes.add(e);
                              }
                              selectedServicesRequired.value =
                                  SignageServicesRequiredSelection(
                                servicesRequiredTypes:
                                    currentServicesRequiredTypes,
                                otherServicesRequiredType: '',
                              );
                            },
                            onChanged: (value) {
                              selectedServicesRequired.value =
                                  SignageServicesRequiredSelection(
                                servicesRequiredTypes: selectedServicesRequired
                                        .value?.servicesRequiredTypes ??
                                    [],
                                otherServicesRequiredType: value,
                              );
                            },
                            textEditingController:
                                otherServicesRequiredTypeController,
                            hintText: 'Enter other services required',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter valid services required';
                              }
                              return null;
                            },
                          )
                        : OptionSelectionTile.multiSelect(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () {
                              final currentServicesRequiredTypes =
                                  List<SignageServices>.from(
                                      selectedServicesRequired
                                              .value?.servicesRequiredTypes ??
                                          []);
                              if (currentServicesRequiredTypes.contains(e)) {
                                currentServicesRequiredTypes.remove(e);
                              } else {
                                currentServicesRequiredTypes.add(e);
                              }

                              selectedServicesRequired.value =
                                  SignageServicesRequiredSelection(
                                servicesRequiredTypes:
                                    currentServicesRequiredTypes,
                                otherServicesRequiredType: '',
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
          onProceed: selectedServicesRequired.value == null
              ? null
              : () {
                  if (selectedServicesRequired.value?.servicesRequiredTypes
                          .contains(SignageServices.others) ??
                      false) {
                    if (formKey.currentState!.validate() == false) {
                      return;
                    }

                    selectedServicesRequired
                        .value = (selectedServicesRequired.value ??
                            SignageServicesRequiredSelection(
                              servicesRequiredTypes: [SignageServices.others],
                              otherServicesRequiredType: '',
                            ))
                        .copyWith(
                      otherServicesRequiredType:
                          otherServicesRequiredTypeController.text.trim(),
                    );
                    otherServicesRequiredTypeController.text = '';
                  }
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
