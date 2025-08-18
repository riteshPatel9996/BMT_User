import 'package:bookmytask/feature/enquiry/enquiry_forms/hd_cleaning/property_size_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/hd_cleaning/property_state_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/hd_cleaning/property_type_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_header.dart';
import 'package:bookmytask/feature/enquiry/enquiry_steps.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class HdCleaningEnquiryForm extends HookWidget {
  const HdCleaningEnquiryForm({
    super.key,
    required this.serviceName,
    required this.onFlowStepCompleted,
    required this.serviceDescription,
  });

  final String serviceName;
  final String serviceDescription;
  final Function(List<EnquiryData> flowSteps, bool isTheLastStep)
      onFlowStepCompleted;

  @override
  Widget build(BuildContext context) {
    final scrollController = useScrollController();
    final steps = useState(HdCleaningEnquirySteps.values);
    final currentStep = useState<int>(0);
    final selectedPropertyType = useState<PropertyType?>(null);
    final selectedPropertyState = useState<PropertyState?>(null);
    final selectedPropertySize = useState<PropertySize?>(null);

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
          case HdCleaningEnquirySteps.propertyType:
            return PropertyTypeForm(
              selectedPropertyType: selectedPropertyType,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      type: EnquiryDataType.singleSelect,
                      title: 'Property Type',
                      selectedOption: selectedPropertyType.value?.name ?? '',
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case HdCleaningEnquirySteps.propertyState:
            return PropertyStateForm(
              selectedPropertyState: selectedPropertyState,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      type: EnquiryDataType.singleSelect,
                      title: 'Property State',
                      selectedOption: selectedPropertyState.value?.name ?? '',
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case HdCleaningEnquirySteps.propertySize:
            return PropertySizeForm(
              selectedPropertySize: selectedPropertySize,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      type: EnquiryDataType.singleSelect,
                      title: 'Property Size',
                      selectedOption: selectedPropertySize.value?.name ?? '',
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
              options: selectedPropertyType.value == PropertyType.apartment
                  ? PropertySize.bhkOptions
                  : PropertySize.sqftOptions,
            );
          default:
            return const SizedBox.shrink();
        }
      }),
    );
  }
}
