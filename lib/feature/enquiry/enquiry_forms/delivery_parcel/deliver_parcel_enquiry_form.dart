import 'package:bookmytask/core/extensions/list.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/delivery_parcel/address_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/delivery_parcel/address_point_review_widget.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/delivery_parcel/confidential_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/delivery_parcel/parcel_type_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/delivery_parcel/rearrange_points_view.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/delivery_parcel/select_weight_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_header.dart';
import 'package:bookmytask/feature/enquiry/enquiry_steps.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DeliverParcelEnquiryForm extends HookWidget {
  const DeliverParcelEnquiryForm({
    super.key,
    required this.flowId,
    required this.serviceName,
    required this.onFlowStepCompleted,
    required this.serviceDescription,
  });

  final int flowId;
  final Function(List<EnquiryData> flowSteps, bool isTheLastStep)
      onFlowStepCompleted;

  final String serviceName;
  final String serviceDescription;
  @override
  Widget build(BuildContext context) {
    final scrollController = useScrollController();

    final steps = useState(DeliveryEnquirySteps.steps(flowId));
    final currentStep = useState(0);
    final confidential = useState<Confidential?>(null);
    final selectedWeight = useState<WeightOptionSelection?>(null);
    final selectedParcelType = useState<ParcelTypeSelection?>(null);
    final addressData = useState<EnquiryData>(EnquiryData(
        type: EnquiryDataType.multiAddress, title: 'Address Points'));

    return EnquiryFormHeader(
      serviceName: serviceName,
      serviceDescription: serviceDescription,
      scrollController: scrollController,
      child: Builder(
        builder: (context) {
          switch (steps.value[currentStep.value]) {
            case (DeliveryEnquirySteps.allParcelWeight ||
                  DeliveryEnquirySteps.bigParcelWeight ||
                  DeliveryEnquirySteps.smallParcelWeight):
              return SelectWeightForm(
                onWeightSelected: (weight) => selectedWeight.value = weight,
                parcelSize: switch (steps.value[currentStep.value]) {
                  DeliveryEnquirySteps.allParcelWeight => ParcelSize.all,
                  DeliveryEnquirySteps.bigParcelWeight => ParcelSize.big,
                  DeliveryEnquirySteps.smallParcelWeight => ParcelSize.small,
                  _ => ParcelSize.all,
                },
                selectedWeight: selectedWeight.value,
                currentStep: currentStep.value,
                totalSteps: steps.value.length,
                onProceed: () {
                  onFlowStepCompleted(
                    [
                      EnquiryData(
                        type: EnquiryDataType.singleSelect,
                        title: 'Parcel Weight',
                        selectedOption: selectedWeight.value?.weightOption ==
                                WeightOption.others
                            ? selectedWeight.value?.otherWeight
                            : selectedWeight.value?.weightOption.label ?? '',
                      ),
                    ],
                    currentStep.value == steps.value.length - 1,
                  );
                  currentStep.value++;
                },
              );
            case DeliveryEnquirySteps.confidential:
              return ConfidentialForm(
                totalSteps: steps.value.length,
                currentStep: currentStep.value,
                isConfidential: confidential,
                onProceed: () {
                  onFlowStepCompleted(
                    [
                      EnquiryData(
                        type: EnquiryDataType.singleSelect,
                        title: 'Confidential Parcel',
                        selectedOption: confidential.value?.title,
                      ),
                    ],
                    currentStep.value == steps.value.length - 1,
                  );
                  currentStep.value++;
                },
              );
            case DeliveryEnquirySteps.parcelType:
              return ParcelTypeForm(
                selectedParcelType: selectedParcelType.value,
                onParcelTypeSelected: (parcelType) =>
                    selectedParcelType.value = parcelType,
                onProceed: () {
                  onFlowStepCompleted([
                    EnquiryData(
                      type: EnquiryDataType.singleSelect,
                      title: 'Parcel Type',
                      selectedOption: selectedParcelType.value?.parcelType ==
                              ParcelType.others
                          ? selectedParcelType.value?.customParcelType
                          : selectedParcelType.value?.parcelType.label ?? '',
                    ),
                    EnquiryData(
                      type: EnquiryDataType.inputs,
                      title: 'Additional Parcel Information',
                      inputs: [
                        InputFlowElement(
                          type: InputType.checkbox,
                          key: 'Package is oversized',
                          value: selectedParcelType.value?.isParcelOversized ==
                                  true
                              ? 'Yes'
                              : 'No',
                        ),
                        InputFlowElement(
                          type: InputType.checkbox,
                          key: 'Need a delivery partner with a bag',
                          value: selectedParcelType.value?.needABag == true
                              ? 'Yes'
                              : 'No',
                        ),
                      ],
                    ),
                  ], currentStep.value == steps.value.length - 1);
                  currentStep.value++;
                },
                currentStep: currentStep.value,
                totalSteps: steps.value.length,
              );
            case DeliveryEnquirySteps.pickUpPoint:
              return AddressTypeForm(
                key: const ValueKey('pickUpPoint'),
                addressPoint: addressData.value.addressPoints?.firstOrNull,
                label: 'Pick-up details',
                onProceed: (addressPoint) {
                  addressData.value =
                      addressData.value.addAddressPoint(addressPoint);
                  currentStep.value++;
                },
                currentStep: currentStep.value,
                totalSteps: steps.value.length,
              );
            case DeliveryEnquirySteps.deliveryPoint:
              return AddressTypeForm(
                key: const ValueKey('deliveryPoint'),
                addressPoint:
                    addressData.value.addressPoints?.getAtIndexOrNull(1),
                label: 'Delivery details',
                currentStep: currentStep.value,
                totalSteps: steps.value.length,
                onProceed: (addressPoint) {
                  addressData.value =
                      addressData.value.addAddressPoint(addressPoint);
                  currentStep.value++;
                },
              );
            case DeliveryEnquirySteps.additionalDeliveryPoint:
              return AddressTypeForm(
                key: const ValueKey('additionalDeliveryPoint'),
                addressPoint: addressData.value.addressPoints?.getAtIndexOrNull(
                    addressData.value.addressPoints?.length ?? 0),
                label: 'Additional delivery details',
                currentStep: currentStep.value,
                totalSteps: steps.value.length,
                onProceed: (addressPoint) {
                  addressData.value =
                      addressData.value.addAddressPoint(addressPoint);
                  currentStep.value++;
                },
              );
            case DeliveryEnquirySteps.rearrangePoints:
              return RearrangePointsView(
                addressPoints: addressData.value.addressPoints ?? [],
                totalSteps: steps.value.length,
                currentStep: currentStep.value,
                onProceed: (addressPoints) {
                  addressData.value =
                      addressData.value.copyWith(addressPoints: addressPoints);
                  currentStep.value++;
                },
              );
            case DeliveryEnquirySteps.pointReview:
              return AddressPointReviewWidget(
                addressPoints: addressData.value.addressPoints ?? [],
                totalSteps: steps.value.length,
                currentStep: currentStep.value,
                onProceed: () {
                  onFlowStepCompleted(
                    [addressData.value],
                    currentStep.value == steps.value.length - 1,
                  );
                  if (currentStep.value < steps.value.length - 1) {
                    currentStep.value++;
                  }
                },
                onAddAdditionalPoint: () {
                  steps.value = [
                    ...steps.value,
                    DeliveryEnquirySteps.additionalDeliveryPoint,
                    DeliveryEnquirySteps.pointReview,
                  ];
                  currentStep.value++;
                },
                onRearrangePoints: () {
                  steps.value = [
                    ...steps.value,
                    DeliveryEnquirySteps.rearrangePoints,
                    DeliveryEnquirySteps.pointReview,
                  ];
                  currentStep.value++;
                },
              );
            default:
              return Container();
          }
        },
      ),
    );
  }
}
