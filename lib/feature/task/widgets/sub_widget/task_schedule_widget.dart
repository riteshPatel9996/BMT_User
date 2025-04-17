import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:intl/intl.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/booking_notifier.dart';

class TaskScheduleBottomSheet {
  final BuildContext context;

  TaskScheduleBottomSheet({
    required this.context,
  });

  Future<Map<String, dynamic>?> show() async {
    return await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _TaskScheduleContent(),
    );
  }
}

class _TaskScheduleContent extends ConsumerStatefulWidget {
  @override
  ConsumerState<_TaskScheduleContent> createState() => _TaskScheduleContentState();
}

class _TaskScheduleContentState extends ConsumerState<_TaskScheduleContent> {
  late final DateTime now = DateTime.now();
  late final List<String> timeSlots = _generateTimeSlots();
  late final List<DateTime> dates = _generateDates();
  
  // These will be initialized based on previously saved values
  late int selectedDateIndex;
  late int selectedTimeIndex;
  late List<bool> timeSlotEnabled;

  @override
  void initState() {
    super.initState();
    _initializeSelections();
  }
  
  void _initializeSelections() {
    // Get previously selected datetime if available
    final bookingData = ref.read(bookingProvider);
    final savedDateTime = bookingData.taskSchedule;
    
    if (savedDateTime != null) {
      // Find matching date
      selectedDateIndex = dates.indexWhere((date) => 
        date.year == savedDateTime.year && 
        date.month == savedDateTime.month && 
        date.day == savedDateTime.day
      );
      
      // If date not found in our list (might be too far in the future), default to first day
      if (selectedDateIndex < 0) selectedDateIndex = 0;
      
      // Find matching time slot
      final formattedTime = _formatTimeForMatching(savedDateTime.hour, savedDateTime.minute);
      selectedTimeIndex = timeSlots.indexWhere((slot) => slot == formattedTime);
      
      // If time not found, default to no selection
      if (selectedTimeIndex < 0) selectedTimeIndex = -1;
    } else {
      // Default selections if no saved datetime
      selectedDateIndex = 0;
      selectedTimeIndex = -1;
    }
    
    // Initialize the time slot enabling states
    timeSlotEnabled = _updateTimeSlotStates();
  }
  
  String _formatTimeForMatching(int hour, int minute) {
    int displayHour = hour;
    final String period = hour >= 12 ? 'PM' : 'AM';
    
    // Convert to 12-hour format
    if (hour > 12) {
      displayHour = hour - 12;
    } else if (hour == 0) {
      displayHour = 12;
    }
    
    // Format with leading zeros
    final formattedHour = displayHour.toString().padLeft(2, '0');
    final formattedMinute = minute.toString().padLeft(2, '0');
    
    return '$formattedHour:$formattedMinute $period';
  }

  List<DateTime> _generateDates() {
    return List.generate(
      28, // Show dates for 4 weeks
      (index) => DateTime(now.year, now.month, now.day + index),
    );
  }

  List<String> _generateTimeSlots() {
    List<String> slots = [];
    // Start at 9:00 AM (9 hours)
    DateTime time = DateTime(2025, 1, 1, 9, 0);
    // End at 8:00 PM (20 hours)
    final endTime = DateTime(2025, 1, 1, 20, 0);

    while (time.isBefore(endTime) || time.isAtSameMomentAs(endTime)) {
      // Add time in 12-hour format with leading zeros
      final hour = time.hour > 12 ? time.hour - 12 : time.hour;
      final period = time.hour >= 12 ? 'PM' : 'AM';
      final formattedHour = hour.toString().padLeft(2, '0');
      final formattedMinute = time.minute.toString().padLeft(2, '0');
      
      slots.add('$formattedHour:$formattedMinute $period');
      time = time.add(const Duration(minutes: 30));
    }
    return slots;
  }

  List<bool> _updateTimeSlotStates() {
    List<bool> enabled = List.filled(timeSlots.length, true);
    
    // Only apply time filtering for the current day
    if (selectedDateIndex == 0) {
      for (int i = 0; i < timeSlots.length; i++) {
        final slot = timeSlots[i];
        final parts = slot.split(':');
        final hourMinute = parts[1].split(' ');
        
        int hour = int.parse(parts[0]);
        int minute = int.parse(hourMinute[0]);
        final isPm = hourMinute[1] == 'PM';
        
        // Convert to 24-hour format
        if (isPm && hour != 12) {
          hour += 12;
        } else if (!isPm && hour == 12) {
          hour = 0;
        }
        
        final slotTime = DateTime(now.year, now.month, now.day, hour, minute);
        
        // Disable if the time slot is in the past or current hour
        if (slotTime.isBefore(now) || (slotTime.hour == now.hour && slotTime.day == now.day)) {
          enabled[i] = false;
        }
      }
    }
    
    // If the selected time is no longer enabled, reset it
    if (selectedTimeIndex >= 0 && !enabled[selectedTimeIndex]) {
      selectedTimeIndex = -1;
    }
    
    return enabled;
  }

  void _onDateSelected(int index) {
    setState(() {
      selectedDateIndex = index;
      timeSlotEnabled = _updateTimeSlotStates();
    });
  }

  void _onTimeSelected(int index) {
    if (timeSlotEnabled[index]) {
      setState(() {
        selectedTimeIndex = index;
      });
    }
  }

  void _onProceed() {
    if (selectedTimeIndex < 0) return;
    
    final selectedTime = timeSlots[selectedTimeIndex];
    final selectedDate = dates[selectedDateIndex];
    
    // Parse the selected time - Fix parsing logic for "02:00 PM" format
    final timeParts = selectedTime.split(' '); // Split into "02:00" and "PM"
    final timeComponents = timeParts[0].split(':'); // Split "02:00" into "02" and "00"
    
    int hour = int.parse(timeComponents[0]);
    int minute = int.parse(timeComponents[1]);
    final isPm = timeParts[1] == 'PM';
    
    // Convert to 24-hour format
    if (isPm && hour != 12) {
      hour += 12;
    } else if (!isPm && hour == 12) {
      hour = 0;
    }
    
    // Create DateTime with the correct time
    final scheduledDateTime = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      hour,
      minute,
    );
    
    // For debugging
    print('Selected time: $selectedTime');
    print('Parsed hour: $hour, minute: $minute, isPM: $isPm');
    print('Created DateTime: $scheduledDateTime');
    
    // Save the scheduled time to the booking provider
    ref.read(bookingProvider.notifier).updateTaskSchedule(scheduledDateTime);

    Navigator.pop(context, {
      'date': selectedDate,
      'time': selectedTime,
      'dateTime': scheduledDateTime,
    });
  }

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _getFormattedMonth(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return SymmetricPadding(
      vertical: 24,
      horizontal: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select your preferred date',
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceMedium,
          // Date selector
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.1,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: dates.length,
              itemBuilder: (context, index) {
                final date = dates[index];
                final isSelected = index == selectedDateIndex;
                
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Tooltip(
                    message: _getFormattedMonth(date),
                    child: InkWell(
                      onTap: () => _onDateSelected(index),
                      child: Container(
                        width: 64,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : const Color(0xFFF2F2F2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${date.day}',
                              style: appTextTheme.titleMedium?.copyWith(
                                color: isSelected ? Colors.white : Colors.black54,
                              ),
                            ),
                            verticalSpaceRegular,
                            Text(
                              _getDayName(date.weekday),
                              style: appTextTheme.titleSmall?.copyWith(
                                fontSize: 14,
                                color: isSelected ? Colors.white : Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          verticalSpaceMedium,
          const Divider(color: Color(0xFFE0E0E0)),
          verticalSpaceMedium,
          Text(
            'Select task start time',
            style: appTextTheme.titleMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceMedium,
          // Time selector grid
          Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.4,
            ),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 2,
              ),
              itemCount: timeSlots.length,
              itemBuilder: (context, index) {
                final isEnabled = timeSlotEnabled[index];
                final isSelected = index == selectedTimeIndex;
                
                return InkWell(
                  onTap: isEnabled ? () => _onTimeSelected(index) : null,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xFFE0E0E0),
                      ),
                      color: !isEnabled 
                          ? Colors.grey.withOpacity(0.3)
                          : isSelected
                              ? AppColors.primary.withOpacity(0.1)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Center(
                      child: Text(
                        timeSlots[index],
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: !isEnabled
                              ? Colors.grey.withOpacity(0.7)
                              : isSelected
                                  ? AppColors.primary
                                  : Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          verticalSpaceMedium,
          // Proceed button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              onPressed: selectedTimeIndex >= 0 ? _onProceed : null,
              child: Text(
                'Proceed',
                style: appTextTheme.displaySmall?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
