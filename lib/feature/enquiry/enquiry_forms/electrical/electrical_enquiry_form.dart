import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/choose_your_space_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/date_time_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/premise_status_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/electrical/control_and_automate_activities_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/electrical/premise_area_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_header.dart';
import 'package:bookmytask/feature/enquiry/enquiry_steps.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class ElectricalEnquiryForm extends HookWidget {
  const ElectricalEnquiryForm({
    super.key,
    required this.serviceName,
    required this.onFlowStepCompleted,
    required this.serviceDescription,
  });

  final String serviceName;
  final Function(List<EnquiryData> flowSteps, bool isTheLastStep)
      onFlowStepCompleted;
  final String serviceDescription;
  @override
  Widget build(BuildContext context) {
    final steps = useState(ElectricalEnquirySteps.values);
    final currentStep = useState(0);
    final scrollController = useScrollController();
    final selectedChooseYourSpace = useState<ChooseYourSpaceSelection?>(null);
    final areaOfPremiseController = useTextEditingController();
    final selectedPremiseStatus = useState<PremiseStatus?>(null);
    final selectedControlAndAutomateActivities =
        useState<List<ControlAndAutomateActivities>>([]);
    final dateTime = useState<DateTime?>(null);
    void increaseStep() {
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
          case ElectricalEnquirySteps.chooseYourSpace:
            return ChooseYourSpaceForm(
              key: const ValueKey('electrical_choose_your_space_form'),
              selectedSpaceChoice: selectedChooseYourSpace,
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
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case ElectricalEnquirySteps.premiseArea:
            return PremiseAreaForm(
              textEditingController: areaOfPremiseController,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Help us with the area of your premise',
                      type: EnquiryDataType.inputs,
                      inputs: [
                        InputFlowElement(
                          type: InputType.text,
                          key: 'Premise area(sqft)',
                          value: areaOfPremiseController.text,
                        ),
                      ],
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case ElectricalEnquirySteps.premiseStatus:
            return PremiseStatusForm(
              key: const ValueKey('electrical_premise_status_form'),
              selectedPremiseStatus: selectedPremiseStatus,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'The status of your premises',
                      type: EnquiryDataType.singleSelect,
                      selectedOption: selectedPremiseStatus.value?.title,
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
              premiseStatuses: PremiseStatus.electrical,
              title: 'The status of your premises',
            );
          case ElectricalEnquirySteps.controlAndAutomateActivities:
            return ControlAndAutomateActivitiesForm(
              key: const ValueKey(
                  'electrical_control_and_automate_activities_form'),
              selectedControlAndAutomateActivities:
                  selectedControlAndAutomateActivities,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title:
                          'You want to control and automate which activities?',
                      type: EnquiryDataType.multiSelect,
                      selectedOptions: selectedControlAndAutomateActivities
                          .value
                          .map((e) => e.title)
                          .toList(),
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case ElectricalEnquirySteps.selectDateTime:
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
                          value: formatDateTime(dateTime.value!),
                        ),
                      ],
                    ),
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
