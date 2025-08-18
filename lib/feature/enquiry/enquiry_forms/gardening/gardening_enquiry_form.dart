import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/choose_your_space_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/date_time_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/tell_us_more_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/upload_media_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/gardening/dedicated_time_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/gardening/gardening_services_required_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/gardening/greenscape_description_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_header.dart';
import 'package:bookmytask/feature/enquiry/enquiry_steps.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class GardeningEnquiryForm extends HookWidget {
  const GardeningEnquiryForm(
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
    final steps = useState(GardeningEnquirySteps.values);
    final currentStep = useState(0);
    final scrollController = useScrollController();
    final selectedServicesRequired = useState<List<GardeningServices>>([]);
    final selectedSpaceChoice = useState<ChooseYourSpaceSelection?>(null);
    final selectedDedicatedTime = useState<DedicatedTime?>(null);
    final selectedGreenscapeDescription =
        useState<List<GreenscapeDescription>>([]);
    final selectedReferenceMedia = useState<EnquiryData?>(null);
    final tellUsMoreController = useTextEditingController();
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
          case GardeningEnquirySteps.servicesRequired:
            return GardeningServicesRequiredForm(
              selectedServicesRequired: selectedServicesRequired,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Services Required',
                      type: EnquiryDataType.multiSelect,
                      selectedOptions: selectedServicesRequired.value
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
          case GardeningEnquirySteps.chooseYourSpace:
            return ChooseYourSpaceForm(
              key: const ValueKey('gardening_choose_your_space_form'),
              selectedSpaceChoice: selectedSpaceChoice,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Choose your space',
                      type: EnquiryDataType.singleSelect,
                      selectedOption: selectedSpaceChoice.value?.spaceChoice ==
                              SpaceChoice.others
                          ? selectedSpaceChoice.value?.otherSpaceChoice
                          : selectedSpaceChoice.value?.spaceChoice.title,
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case GardeningEnquirySteps.dedicatedTime:
            return DedicatedTimeForm(
              selectedDedicatedTime: selectedDedicatedTime,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title:
                          'How much time are you willing to dedicate for maintaining the Garden?',
                      type: EnquiryDataType.singleSelect,
                      selectedOption: selectedDedicatedTime.value?.title,
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case GardeningEnquirySteps.greenscapeDescription:
            return GreenscapeDescriptionForm(
              selectedGreenscapeDescription: selectedGreenscapeDescription,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'What best describes your dream Greenscape?',
                      type: EnquiryDataType.multiSelect,
                      selectedOptions: selectedGreenscapeDescription.value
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
          case GardeningEnquirySteps.referenceMedia:
            return UploadMediaForm(
              key: const ValueKey('gardening_reference_media_form'),
              selectedMedia: selectedReferenceMedia,
              title:
                  'Upload a reference image or drawing of your garden layout',
              onProceed: (xfile) {
                onFlowStepCompleted(
                  [
                    selectedReferenceMedia.value!,
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case GardeningEnquirySteps.tellUsMore:
            return TellUsMoreForm(
              key: const ValueKey('gardening_tell_us_more_form'),
              textEditingController: tellUsMoreController,
              title:
                  'Tell us more about your gardening requirements (e.g., plants, existing concerns, etc.)',
              hintText:
                  'E.g., I’d like a mix of flowering plants and herbs, concerns about water drainage, need low-maintenance options.',
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Tell us more about your gardening requirements',
                      type: EnquiryDataType.inputs,
                      inputs: [
                        InputFlowElement(
                          type: InputType.text,
                          key: 'tellUsMore',
                          value: tellUsMoreController.text,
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
          case GardeningEnquirySteps.selectDateTime:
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
                            value: formatDateTime(dateTime.value!)),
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
