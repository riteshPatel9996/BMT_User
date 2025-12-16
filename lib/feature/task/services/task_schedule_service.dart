import 'package:bookmytask/feature/task/models/slot_availability_model.dart';
import 'package:bookmytask/feature/task/providers/slot_availability_provider.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/profile/provider/get_user_service_bookings_provider.dart';
import 'package:bookmytask/feature/task/providers/fetch_booking_confirmed.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';

class TaskScheduleService {
  final WidgetRef ref;

  TaskScheduleService(this.ref);

  List<DateTime> generateDates() {
    final now = DateTime.now();
    return List.generate(
      28,
      (index) => DateTime(now.year, now.month, now.day + index),
    );
  }

  /// Check slot availability from API
  Future<SlotAvailabilityResponse?> checkSlotAvailability({
    required List<int> serviceIds,
    required DateTime selectedDate,
    String? pincode,
  }) async {
    try {
      // Get pincode from booking data if not provided
      final bookingData = ref.read(bookingProvider);
      final finalPincode = pincode ?? bookingData.address?.pincode ?? '400050';

      // Format date for API
      final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

      // Check availability
      final availabilityParams = {
        'pincode': finalPincode,
        'date': formattedDate,
        'service_ids': serviceIds,
        'timezone': 'Asia/Kolkata',
      };

      final availabilityResult =
          await ref.read(slotAvailabilityProvider(availabilityParams).future);

      return availabilityResult;
    } catch (e) {
      debugPrint('Error checking slot availability: $e');
      return null;
    }
  }

  /// Convert API time slots (24-hour) to display format (12-hour)
  /// Only includes slots where available: true
  List<String> convertApiTimeSlotsToDisplay(List<TimeSlot> apiTimeSlots) {
    return apiTimeSlots
        .where((slot) => slot.available == true) // Only show available slots
        .map((slot) {
          final time = slot.time ?? '';
          if (time.isEmpty) return '';

          final parts = time.split(':');
          if (parts.length != 2) return time;

          final hour = int.parse(parts[0]);
          final minute = parts[1];

          if (hour == 0) {
            return '12:$minute AM';
          } else if (hour < 12) {
            return '${hour.toString().padLeft(2, '0')}:$minute AM';
          } else if (hour == 12) {
            return '12:$minute PM';
          } else {
            return '${(hour - 12).toString().padLeft(2, '0')}:$minute PM';
          }
        })
        .where((time) => time.isNotEmpty)
        .toList();
  }

  /// Get availability status for each slot
  /// Only includes slots where available: true
  List<bool> getSlotAvailability(List<TimeSlot> apiTimeSlots) {
    // Filter to only available slots, then return all true (since we already filtered)
    return apiTimeSlots
        .where((slot) => slot.available == true)
        .map((_) => true)
        .toList();
  }

  /// Check which slots should be enabled (not in past for today)
  List<bool> getEnabledSlots({
    required List<String> timeSlots,
    required DateTime selectedDate,
  }) {
    if (timeSlots.isEmpty) return [];

    final now = DateTime.now();
    final isToday = selectedDate.year == now.year &&
        selectedDate.month == now.month &&
        selectedDate.day == now.day;

    List<bool> enabled = List.filled(timeSlots.length, true);

    // Only apply time filtering for today
    if (isToday) {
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
        if (slotTime.isBefore(now) ||
            (slotTime.hour == now.hour && slotTime.day == now.day)) {
          enabled[i] = false;
        }
      }
    }

    return enabled;
  }

  /// Find index of current booking time slot (for rescheduling)
  int? findCurrentBookingSlotIndex({
    required List<String> timeSlots,
    required DateTime currentBookingTime,
    required DateTime selectedDate,
  }) {
    final currentBookingDate = currentBookingTime.toLocal();
    
    // Check if selected date matches current booking date
    if (selectedDate.year != currentBookingDate.year ||
        selectedDate.month != currentBookingDate.month ||
        selectedDate.day != currentBookingDate.day) {
      return null;
    }

    // Convert current booking time to display format
    final currentHour = currentBookingDate.hour;
    final currentMinute = currentBookingDate.minute;

    String currentTimeDisplay;
    if (currentHour == 0) {
      currentTimeDisplay = '12:${currentMinute.toString().padLeft(2, '0')} AM';
    } else if (currentHour < 12) {
      currentTimeDisplay =
          '${currentHour.toString().padLeft(2, '0')}:${currentMinute.toString().padLeft(2, '0')} AM';
    } else if (currentHour == 12) {
      currentTimeDisplay = '12:${currentMinute.toString().padLeft(2, '0')} PM';
    } else {
      currentTimeDisplay =
          '${(currentHour - 12).toString().padLeft(2, '0')}:${currentMinute.toString().padLeft(2, '0')} PM';
    }

    final index = timeSlots.indexOf(currentTimeDisplay);
    return index >= 0 ? index : null;
  }

  /// Find first available slot index
  int? findFirstAvailableSlotIndex({
    required List<bool> timeSlotAvailable,
    required List<bool> timeSlotEnabled,
  }) {
    for (int i = 0; i < timeSlotAvailable.length; i++) {
      if (timeSlotAvailable[i] && timeSlotEnabled[i]) {
        return i;
      }
    }
    return null;
  }

  /// Convert display time to DateTime
  DateTime convertDisplayTimeToDateTime({
    required String displayTime,
    required DateTime selectedDate,
  }) {
    final timeParts = displayTime.split(' ');
    final timeComponents = timeParts[0].split(':');

    int hour = int.parse(timeComponents[0]);
    int minute = int.parse(timeComponents[1]);
    final isPm = timeParts[1] == 'PM';

    // Convert to 24-hour format
    if (isPm && hour != 12) {
      hour += 12;
    } else if (!isPm && hour == 12) {
      hour = 0;
    }

    return DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      hour,
      minute,
    );
  }

  /// Save selected schedule to booking provider
  void saveSchedule(DateTime scheduledDateTime) {
    ref.read(bookingProvider.notifier).updateTaskSchedule(scheduledDateTime);
  }

  /// Reschedule booking
  Future<bool> rescheduleBooking({
    required int bookingId,
    required DateTime newScheduleSlot,
    DateTime? currentScheduleTime,
  }) async {
    try {
      final currentTime = DateTime.now();

      // Validate new time is in future
      if (newScheduleSlot.isBefore(currentTime)) {
        _showErrorMessage('New schedule time must be in the future');
        return false;
      }

      // Check if current schedule time is less than 3 hours away
      if (currentScheduleTime != null) {
        final difference = currentScheduleTime.difference(currentTime);
        if (difference.inHours < 3) {
          _showErrorMessage(
              'You cannot reschedule a task less than 3 hours before the service start time.');
          return false;
        }
      }

      // Check if same time
      if (currentScheduleTime != null &&
          newScheduleSlot.isAtSameMomentAs(currentScheduleTime)) {
        _showErrorMessage('Please select a different time to reschedule');
        return false;
      }

      // Call reschedule API
      final rescheduleResult =
          await ref.read(taskRepositoryProvider).rescheduleBookingApi(
                bookingId: bookingId,
                newScheduleSlot: newScheduleSlot,
              );

      return rescheduleResult.fold(
        (failure) {
          _showErrorMessage('Failed to reschedule: ${failure.message}');
          return false;
        },
        (success) {
          if (success.success == true) {
            // Invalidate providers to refresh data
            ref.invalidate(bookingConfirmedProvider(bookingId));
            ref.invalidate(getServiceBookingDetailsProvider(bookingId));
            _showSuccessMessage('Task rescheduled successfully!');
            return true;
          } else {
            _showErrorMessage(
                success.message ?? 'Failed to reschedule the task');
            return false;
          }
        },
      );
    } catch (e) {
      _showErrorMessage('An error occurred: ${e.toString()}');
      return false;
    }
  }

  /// Get day name from weekday
  String getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  /// Get formatted month
  String getFormattedMonth(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  void _showErrorMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red,
      textColor: Colors.white,
    );
  }

  void _showSuccessMessage(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.green,
      textColor: Colors.white,
    );
  }
}

