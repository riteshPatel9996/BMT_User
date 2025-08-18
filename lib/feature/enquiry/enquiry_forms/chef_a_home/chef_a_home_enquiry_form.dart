import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/chef_a_home/event_type_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/chef_a_home/food_preference_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/chef_a_home/meal_type_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/chef_a_home/number_of_people_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/chef_a_home/select_cuisine_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/common_forms/date_time_form.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_header.dart';
import 'package:bookmytask/feature/enquiry/enquiry_steps.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class ChefAHomeEnquiryForm extends HookWidget {
  const ChefAHomeEnquiryForm({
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
    final scrollController = useScrollController();
    final steps = useState(ChefAHomeEnquirySteps.values);
    final currentStep = useState<int>(0);
    final dateTime = useState<DateTime?>(null);
    final selectedNumberOfPeople = useState<NumberOfPeopleSelection?>(null);
    final selectedCuisine = useState<CuisineSelection?>(null);
    final selectedMealType = useState<List<MealType>>([]);
    final selectedEventType = useState<EventTypeSelection?>(null);
    final selectedFoodPreference = useState<List<FoodPreference>>([]);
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
          case ChefAHomeEnquirySteps.selectDateTime:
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
          case ChefAHomeEnquirySteps.numberOfPeople:
            return NumberOfPeopleForm(
              selectedNumberOfPeople: selectedNumberOfPeople,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                        title: 'Select number of people',
                        type: EnquiryDataType.singleSelect,
                        selectedOption: selectedNumberOfPeople
                                    .value?.numberOfPeople ==
                                NumberOfPeople.moreThan50
                            ? selectedNumberOfPeople.value?.otherNumberOfPeople
                            : selectedNumberOfPeople.value?.numberOfPeople
                                .toString()),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case ChefAHomeEnquirySteps.selectCuisine:
            return SelectCuisineForm(
              selectedCuisine: selectedCuisine,
              onProceed: () {
                final hasOthers =
                    selectedCuisine.value?.cuisines.contains(Cuisine.others) ??
                        false;
                final selectedCuisines = selectedCuisine.value?.cuisines ?? [];
                if (hasOthers) {
                  selectedCuisines.remove(Cuisine.others);
                }
                final selectedOptions = [
                  ...selectedCuisines.map((e) => e.title),
                  if (hasOthers) ...[selectedCuisine.value?.otherCuisine ?? '']
                ];
                onFlowStepCompleted(
                  [
                    EnquiryData(
                      title: 'Select cuisine',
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
          case ChefAHomeEnquirySteps.mealType:
            return MealTypeForm(
              selectedMealType: selectedMealType,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                        title: 'Select meal type',
                        type: EnquiryDataType.multiSelect,
                        selectedOptions: selectedMealType.value
                            .map((e) => e.toString())
                            .toList()),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case ChefAHomeEnquirySteps.eventType:
            return EventTypeForm(
              selectedEventType: selectedEventType,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                        title: 'Let us know the type of event',
                        type: EnquiryDataType.singleSelect,
                        selectedOption: selectedEventType.value?.eventType ==
                                EventType.other
                            ? selectedEventType.value?.otherEventType
                            : selectedEventType.value?.eventType.toString()),
                  ],
                  currentStep.value == steps.value.length - 1,
                );
                increaseStep();
              },
              totalSteps: steps.value.length,
              currentStep: currentStep.value,
            );
          case ChefAHomeEnquirySteps.foodPreference:
            return FoodPreferenceForm(
              selectedFoodPreference: selectedFoodPreference,
              onProceed: () {
                onFlowStepCompleted(
                  [
                    EnquiryData(
                        title: 'Select food preference',
                        type: EnquiryDataType.multiSelect,
                        selectedOptions: selectedFoodPreference.value
                            .map((e) => e.toString())
                            .toList()),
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
