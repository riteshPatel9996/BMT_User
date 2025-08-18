import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/carpentry/furniture_category_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/carpentry/furniture_type_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/date_time_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/premise_status_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/tell_us_more_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/upload_media_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_header.dart';
import 'package:bookmytask/feature/enquiry/enquiry_steps.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class CarpentryEnquiryForm extends HookWidget {
  const CarpentryEnquiryForm({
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
    final steps = useState(CarpentryEnquirySteps.values);
    final currentStep = useState(0);
    final scrollController = useScrollController();
    final selectedFurnitureCategory =
        useState<FurnitureCategorySelection?>(null);
    final selectedPremiseStatus = useState<PremiseStatus?>(null);
    final selectedFurnitureType = useState<FurnitureTypeSelection?>(null);
    final selectedMedia = useState<EnquiryData>(EnquiryData(
      title: 'Reference Media',
      type: EnquiryDataType.file,
    ));
    final textEditingController = useTextEditingController();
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
          case CarpentryEnquirySteps.furnitureCategory:
            return FurnitureCategoryForm(
              selectedFurnitureCategory: selectedFurnitureCategory,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Furniture Category',
                      type: EnquiryDataType.singleSelect,
                      selectedOption:
                          selectedFurnitureCategory.value?.furnitureCategory ==
                                  FurnitureCategory.others
                              ? selectedFurnitureCategory
                                  .value?.otherFurnitureCategory
                              : selectedFurnitureCategory
                                  .value?.furnitureCategory.title,
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case CarpentryEnquirySteps.furnitureType:
            return FurnitureTypeForm(
              selectedFurnitureType: selectedFurnitureType,
              onProceed: () {
                final hasOthers = selectedFurnitureType.value?.furnitureTypes
                        .contains(FurnitureType.others) ??
                    false;
                final selectedFurnitureTypes =
                    selectedFurnitureType.value?.furnitureTypes ?? [];
                if (hasOthers) {
                  selectedFurnitureTypes.remove(FurnitureType.others);
                }
                final selectedOptions = [
                  ...selectedFurnitureTypes.map((e) => e.title),
                  if (hasOthers) ...[
                    selectedFurnitureType.value?.otherFurnitureType ?? ''
                  ]
                ];
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Furniture Type',
                      type: EnquiryDataType.multiSelect,
                      selectedOptions: selectedOptions,
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case CarpentryEnquirySteps.premiseStatus:
            return PremiseStatusForm(
              key: const ValueKey('carpentry_premise_status_form'),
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
              premiseStatuses: PremiseStatus.carpentry,
              title: 'The status of your premises',
            );
          case CarpentryEnquirySteps.referenceMedia:
            return UploadMediaForm(
              key: const ValueKey('carpentry_upload_media_form'),
              selectedMedia: selectedMedia,
              title:
                  'Upload a reference image or drawing of your layout or furniture',
              onProceed: (xFile) {
                onFlowStepCompleted(
                  [
                    selectedMedia.value.copyWith(
                      title:
                          'Upload a reference image or drawing of your layout or furniture',
                    ),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case CarpentryEnquirySteps.tellUsMore:
            return TellUsMoreForm(
              key: const ValueKey('carpentry_tell_us_more_form'),
              textEditingController: textEditingController,
              title:
                  'Tell us more about the furniture you need, including finishes, functionality, and any specific requirements',
              hintText:
                  'E.g., Wooden finish, need a study table with storage, space for 4 people, adjustable height, etc. ',
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Tell us more about the furniture you need',
                      type: EnquiryDataType.inputs,
                      inputs: [
                        InputFlowElement(
                          key: 'finish',
                          value: textEditingController.text,
                          type: InputType.text,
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
          case CarpentryEnquirySteps.selectDateTime:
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
