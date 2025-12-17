import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum EventType {
  party,
  guestVisit,
  pooja,
  celebration,
  corporate,

  other;

  String get title => switch (this) {
        party => 'Party (Any)',
        guestVisit => 'Guest Visit',
        pooja => 'Pooja',
        celebration => 'Celebration',
        corporate => 'Corporate',
        other => 'Other',
      };
}

class EventTypeSelection {
  EventTypeSelection({
    required this.eventType,
    required this.otherEventType,
  });

  final EventType eventType;
  final String otherEventType;

  @override
  String toString() {
    return 'EventTypeSelection(eventType: $eventType, otherEventType: $otherEventType)';
  }

  EventTypeSelection copyWith({
    EventType? eventType,
    String? otherEventType,
  }) {
    return EventTypeSelection(
      eventType: eventType ?? this.eventType,
      otherEventType: otherEventType ?? this.otherEventType,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EventTypeSelection &&
        other.eventType == eventType &&
        other.otherEventType == otherEventType;
  }

  @override
  int get hashCode => eventType.hashCode ^ otherEventType.hashCode;
}

class EventTypeForm extends HookWidget {
  const EventTypeForm({
    super.key,
    required this.selectedEventType,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final ValueNotifier<EventTypeSelection?> selectedEventType;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  static final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final otherEventTypeController = useTextEditingController();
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
                  'Let us know what event you are planning',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                    fontSize: kIsWeb ? 22 : 22.sp,
                  ),
                  maxLines: 5,
                ),
                verticalSpaceSmall,
                ...EventType.values.map(
                  (e) {
                    final isSelected = e == selectedEventType.value?.eventType;
                    return e == EventType.other
                        ? OthersOptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () =>
                                selectedEventType.value = EventTypeSelection(
                              eventType: e,
                              otherEventType: '',
                            ),
                            onChanged: (value) {
                              selectedEventType.value = EventTypeSelection(
                                eventType: e,
                                otherEventType: value,
                              );
                            },
                            textEditingController: otherEventTypeController,
                            hintText: 'Enter other event type',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter valid event type';
                              }
                              return null;
                            },
                          )
                        : OptionSelectionTile(
                            title: e.title,
                            isSelected: isSelected,
                            value: e,
                            onTap: () =>
                                selectedEventType.value = EventTypeSelection(
                              eventType: e,
                              otherEventType: '',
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
          onProceed: selectedEventType.value == null
              ? null
              : () {
                  if (selectedEventType.value?.eventType == EventType.other) {
                    if (formKey.currentState!.validate() == false) {
                      return;
                    }
                    final trimmedOtherEventType =
                        otherEventTypeController.text.trim();
                    if (trimmedOtherEventType.isEmpty) {
                      context.showSnackbar('Please enter valid event type');
                      return;
                    }
                    selectedEventType.value = (selectedEventType.value ??
                            EventTypeSelection(
                              eventType: EventType.other,
                              otherEventType: '',
                            ))
                        .copyWith(
                      otherEventType: trimmedOtherEventType,
                    );
                    otherEventTypeController.text = '';
                  }
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
