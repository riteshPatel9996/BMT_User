import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/choose_your_space_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/date_time_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/plumbing/demonstration_mode_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/plumbing/quality_tested_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/plumbing/using_water_purifier_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_header.dart';
import 'package:bookmytask/feature/enquiry/enquiry_steps.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class PlumbingEnquiryForm extends HookWidget {
  const PlumbingEnquiryForm(
      {super.key,
      required this.serviceName,
      required this.onFlowStepCompleted,
      required this.serviceDescription});

  final String serviceName;
  final Function(List<EnquiryData> flowSteps, bool isTheLastStep)
      onFlowStepCompleted;
  final String serviceDescription;
  @override
  Widget build(BuildContext context) {
    final steps = useState(PlumbingEnquirySteps.values);
    final currentStep = useState(0);
    final scrollController = useScrollController();
    final selectedChooseYourSpace = useState<ChooseYourSpaceSelection?>(null);
    final usingWaterPurifier = useState<UsingWaterPurifier?>(null);
    final qualityTested = useState<QualityTested?>(null);
    final demonstrationMode = useState<DemonstrationMode?>(null);
    final dateTime = useState<DateTime?>(null);
    increaseStep() {
      if (currentStep.value < steps.value.length - 1) {
        currentStep.value++;
      }
    }

    return EnquiryFormHeader(
      serviceName: serviceName,
      serviceDescription: serviceDescription,
      scrollController: scrollController,
      child: Builder(builder: (context) {
        switch (steps.value[currentStep.value]) {
          case PlumbingEnquirySteps.chooseYourSpace:
            return ChooseYourSpaceForm(
              key: const ValueKey('plumbing_choose_your_space_form'),
              selectedSpaceChoice: selectedChooseYourSpace,
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Choose Your Space',
                      type: EnquiryDataType.singleSelect,
                      selectedOption: selectedChooseYourSpace
                                  .value?.spaceChoice ==
                              SpaceChoice.others
                          ? selectedChooseYourSpace.value?.otherSpaceChoice
                          : selectedChooseYourSpace.value?.spaceChoice.title,
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
            );
          case PlumbingEnquirySteps.usingWaterPurifier:
            return UsingWaterPurifierForm(
              usingWaterPurifier: usingWaterPurifier,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Are you currently using a water purifier?',
                      type: EnquiryDataType.singleSelect,
                      selectedOption: usingWaterPurifier.value?.title,
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case PlumbingEnquirySteps.qualityTested:
            return QualityTestedForm(
              qualityTested: qualityTested,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title:
                          'Have you got your water quality tested in the past?',
                      type: EnquiryDataType.singleSelect,
                      selectedOption: qualityTested.value?.title,
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case PlumbingEnquirySteps.demonstrationMode:
            return DemonstrationModeForm(
              demonstrationMode: demonstrationMode,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title:
                          'Would you like to have the demonstration in-person or virtually? ',
                      type: EnquiryDataType.singleSelect,
                      selectedOption: demonstrationMode.value?.title,
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case PlumbingEnquirySteps.selectDateTime:
            return DateTimeForm(
              title:
                  'Select a date and time for consultation regarding $serviceName',
              dateTime: dateTime,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                        title:
                            'Select a date and time for consultation regarding $serviceName',
                        type: EnquiryDataType.inputs,
                        inputs: [
                          InputFlowElement(
                              type: InputType.text,
                              key: 'date time',
                              value: formatDateTime(dateTime.value!))
                        ]),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          default:
            return const SizedBox.shrink();
        }
      }),
    );
  }
}
