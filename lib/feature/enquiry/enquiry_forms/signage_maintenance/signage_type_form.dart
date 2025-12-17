import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum SignageType {
  backlit,
  nonLit,
  others;

  String get title => switch (this) {
        backlit => 'Backlit',
        nonLit => 'Non-Lit',
        others => 'Others',
      };
}

class SignageTypeSelection {
  SignageTypeSelection({
    required this.signageType,
    required this.otherSignageType,
  });

  final SignageType signageType;
  final String otherSignageType;

  @override
  String toString() {
    return 'SignageTypeSelection(signageType: $signageType, otherSignageType: $otherSignageType)';
  }

  SignageTypeSelection copyWith({
    SignageType? signageType,
    String? otherSignageType,
  }) {
    return SignageTypeSelection(
      signageType: signageType ?? this.signageType,
      otherSignageType: otherSignageType ?? this.otherSignageType,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SignageTypeSelection &&
        other.signageType == signageType &&
        other.otherSignageType == otherSignageType;
  }

  @override
  int get hashCode => signageType.hashCode ^ otherSignageType.hashCode;
}

class SignageTypeForm extends HookWidget {
  const SignageTypeForm({
    super.key,
    required this.selectedSignageType,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<SignageTypeSelection?> selectedSignageType;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherSignageTypeController = useTextEditingController();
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
                  'Signage type',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceSmall,
                ...SignageType.values.map(
                  (e) {
                    final isSelected =
                        e == selectedSignageType.value?.signageType;
                    return e == SignageType.others
                        ? OthersOptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedSignageType.value =
                                SignageTypeSelection(
                              signageType: e,
                              otherSignageType: '',
                            ),
                            onChanged: (value) {
                              selectedSignageType.value = SignageTypeSelection(
                                signageType: e,
                                otherSignageType: value,
                              );
                            },
                            textEditingController: otherSignageTypeController,
                            hintText: 'Enter other signage type',
                          )
                        : OptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedSignageType.value =
                                SignageTypeSelection(
                              signageType: e,
                              otherSignageType: '',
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
          onProceed: selectedSignageType.value == null
              ? null
              : () {
                  if (selectedSignageType.value == SignageType.others) {
                    if (formKey.currentState!.validate() == false) {
                      return;
                    }

                    selectedSignageType.value = (selectedSignageType.value ??
                            SignageTypeSelection(
                              signageType: SignageType.others,
                              otherSignageType: '',
                            ))
                        .copyWith(
                      otherSignageType: otherSignageTypeController.text.trim(),
                    );
                    otherSignageTypeController.text = '';
                  }
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
