import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/upload_media_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/signage_maintenance/signage_detail_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/signage_maintenance/signage_services_required_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/signage_maintenance/signage_type_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_header.dart';
import 'package:bookmytask/feature/enquiry/enquiry_steps.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SignageMaintenanceEnquiryForm extends HookWidget {
  const SignageMaintenanceEnquiryForm({
    super.key,
    required this.flowId,
    required this.serviceName,
    required this.onFlowStepCompleted,
    required this.serviceDescription,
  });

  final int flowId;
  final String serviceName;
  final String serviceDescription;
  final Function(List<EnquiryData> flowSteps, bool isTheLastStep)
      onFlowStepCompleted;

  @override
  Widget build(BuildContext context) {
    final scrollController = useScrollController();
    final selectedSignageDetail = useState<SignageDetailSelection?>(null);
    final selectedSignageType = useState<SignageTypeSelection?>(null);
    final selectedServicesRequired =
        useState<SignageServicesRequiredSelection?>(null);
    final steps = useState(SignageMaintenanceEnquirySteps.values);
    final selectedSignageImage = useState<EnquiryData?>(null);
    final currentStep = useState(0);
    return EnquiryFormHeader(
      serviceName: serviceName,
      serviceDescription: serviceDescription,
      scrollController: scrollController,
      child: Builder(
        builder: (context) {
          switch (steps.value[currentStep.value]) {
            case SignageMaintenanceEnquirySteps.signageDetails:
              return SignageDetailForm(
                selectedSignageDetailType: selectedSignageDetail,
                onProceed: () {
                  onFlowStepCompleted(
                    [
                      EnquiryData(
                        type: EnquiryDataType.singleSelect,
                        title: 'Signage details',
                        selectedOption: selectedSignageDetail
                                    .value?.signageDetailType ==
                                SignageDetailType.others
                            ? selectedSignageDetail.value?.otherSignageDetail
                            : selectedSignageDetail
                                .value?.signageDetailType.title,
                      ),
                    ],
                    currentStep.value == steps.value.length - 1,
                  );
                  currentStep.value++;
                },
                totalSteps: steps.value.length,
                currentStep: currentStep.value,
              );
            case SignageMaintenanceEnquirySteps.signageType:
              return SignageTypeForm(
                selectedSignageType: selectedSignageType,
                onProceed: () {
                  onFlowStepCompleted(
                    [
                      EnquiryData(
                        type: EnquiryDataType.singleSelect,
                        title: 'Signage type',
                        selectedOption:
                            selectedSignageType.value?.signageType ==
                                    SignageType.others
                                ? selectedSignageType.value?.otherSignageType
                                : selectedSignageType.value?.signageType.title,
                      ),
                    ],
                    currentStep.value == steps.value.length - 1,
                  );
                  currentStep.value++;
                },
                totalSteps: steps.value.length,
                currentStep: currentStep.value,
              );
            case SignageMaintenanceEnquirySteps.servicesRequired:
              return SignageServicesRequiredForm(
                selectedServicesRequired: selectedServicesRequired,
                onProceed: () {
                  final hasOthers = selectedServicesRequired
                          .value?.servicesRequiredTypes
                          .contains(SignageServices.others) ??
                      false;
                  onFlowStepCompleted(
                    [
                      EnquiryData(
                        type: EnquiryDataType.multiSelect,
                        title: 'Services required',
                        selectedOptions: [
                          ...(selectedServicesRequired
                                  .value?.servicesRequiredTypes
                                  .map((e) => e.title)
                                  .toList() ??
                              []),
                          if (hasOthers) ...[
                            selectedServicesRequired
                                    .value?.otherServicesRequiredType ??
                                ''
                          ],
                        ],
                      ),
                    ],
                    currentStep.value == steps.value.length - 1,
                  );
                  currentStep.value++;
                },
                totalSteps: steps.value.length,
                currentStep: currentStep.value,
              );
            case SignageMaintenanceEnquirySteps.signageImage:
              return Consumer(builder: (context, ref, child) {
                return UploadMediaForm(
                  selectedMedia: selectedSignageImage,
                  title: 'Upload an image of your signage',
                  onProceed: (xfile) async {
                    onFlowStepCompleted([
                      selectedSignageImage.value!,
                    ], currentStep.value == steps.value.length - 1);
                  },
                  totalSteps: steps.value.length,
                  currentStep: currentStep.value,
                );
              });
            default:
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
