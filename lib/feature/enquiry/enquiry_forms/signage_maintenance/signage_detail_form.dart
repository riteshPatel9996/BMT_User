import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum SignageDetailType {
  vinylFlexSunboard,
  acrylic3dLetters,
  metalAcpWood,
  digitalOutdoorScreen,
  others;

  String get title => switch (this) {
        vinylFlexSunboard => 'Vinyl/ Flex/ Sunboard',
        acrylic3dLetters => 'Acrylic/ 3D Letters',
        metalAcpWood => 'Metal/ ACP Wood',
        digitalOutdoorScreen => 'Digital Outdoor Screen',
        others => 'Others',
      };
}

class SignageDetailSelection {
  SignageDetailSelection({
    required this.signageDetailType,
    required this.otherSignageDetail,
  });

  final SignageDetailType signageDetailType;
  final String otherSignageDetail;

  @override
  String toString() {
    return 'SignageDetailSelection(signageDetailType: $signageDetailType, otherSignageDetail: $otherSignageDetail)';
  }

  SignageDetailSelection copyWith({
    SignageDetailType? signageDetailType,
    String? otherSignageDetail,
  }) {
    return SignageDetailSelection(
      signageDetailType: signageDetailType ?? this.signageDetailType,
      otherSignageDetail: otherSignageDetail ?? this.otherSignageDetail,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SignageDetailSelection &&
        other.signageDetailType == signageDetailType &&
        other.otherSignageDetail == otherSignageDetail;
  }

  @override
  int get hashCode => signageDetailType.hashCode ^ otherSignageDetail.hashCode;
}

class SignageDetailForm extends HookWidget {
  const SignageDetailForm({
    super.key,
    required this.selectedSignageDetailType,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<SignageDetailSelection?> selectedSignageDetailType;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherSignageDetailTypeController = useTextEditingController();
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
                  'Signage details',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceSmall,
                ...SignageDetailType.values.map(
                  (e) {
                    final isSelected =
                        e == selectedSignageDetailType.value?.signageDetailType;
                    return e == SignageDetailType.others
                        ? OthersOptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedSignageDetailType.value =
                                SignageDetailSelection(
                              signageDetailType: e,
                              otherSignageDetail: '',
                            ),
                            onChanged: (value) {
                              selectedSignageDetailType.value =
                                  SignageDetailSelection(
                                signageDetailType: e,
                                otherSignageDetail: value,
                              );
                            },
                            textEditingController:
                                otherSignageDetailTypeController,
                            hintText: 'Enter other signage detail',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter valid signage detail';
                              }
                              return null;
                            },
                          )
                        : OptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () => selectedSignageDetailType.value =
                                SignageDetailSelection(
                              signageDetailType: e,
                              otherSignageDetail: '',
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
          onProceed: selectedSignageDetailType.value == null
              ? null
              : () {
                  if (selectedSignageDetailType.value?.signageDetailType ==
                      SignageDetailType.others) {
                    if (formKey.currentState!.validate() == false) {
                      return;
                    }

                    selectedSignageDetailType.value =
                        (selectedSignageDetailType.value ??
                                SignageDetailSelection(
                                  signageDetailType: SignageDetailType.others,
                                  otherSignageDetail: '',
                                ))
                            .copyWith(
                      otherSignageDetail: otherSignageDetailTypeController.text,
                    );
                    otherSignageDetailTypeController.text = '';
                  }
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
