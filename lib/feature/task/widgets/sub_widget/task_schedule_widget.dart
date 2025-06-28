import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:intl/intl.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/booking_notifier.dart';
import '../../repositories/task_repository.dart';
import '../../providers/fetch_booking_confirmed.dart';
import 'package:fluttertoast/fluttertoast.dart';

class TaskScheduleModelSheet extends StatefulWidget {
  const TaskScheduleModelSheet({
    this.isRescheduling = false,
    this.bookingId,
    this.currentScheduleTime,
    super.key,
  });

  final bool isRescheduling;
  final int? bookingId;
  final DateTime? currentScheduleTime;

  @override
  State<TaskScheduleModelSheet> createState() => _TaskScheduleModelSheetState();
}

class _TaskScheduleModelSheetState extends State<TaskScheduleModelSheet> {
  final DraggableScrollableController _controller =
      DraggableScrollableController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return CommonWebModalSheet(
          child: TaskScheduleContentWeb(
              isRescheduling: widget.isRescheduling,
              bookingId: widget.bookingId,
              currentScheduleTime: widget.currentScheduleTime,
              scrollController: _scrollController));
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.7,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.7, 0.94],
        controller: _controller,
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              TaskScheduleContent(
                scrollController: scrollController,
                isRescheduling: widget.isRescheduling,
                bookingId: widget.bookingId,
                currentScheduleTime: widget.currentScheduleTime,
              ),
            ],
          );
        },
      ),
    );
  }
}

class TaskScheduleContent extends ConsumerStatefulWidget {
  const TaskScheduleContent({
    required this.scrollController,
    this.isRescheduling = false,
    this.bookingId,
    this.currentScheduleTime,
    super.key,
  });

  final ScrollController scrollController;
  final bool isRescheduling;
  final int? bookingId;
  final DateTime? currentScheduleTime;

  @override
  ConsumerState<TaskScheduleContent> createState() =>
      _TaskScheduleContentState();
}

class _TaskScheduleContentState extends ConsumerState<TaskScheduleContent> {
  late final DateTime now = DateTime.now();
  late final List<String> timeSlots = _generateTimeSlots();
  late final List<DateTime> dates = _generateDates();

  late int selectedDateIndex;
  late int selectedTimeIndex;
  late List<bool> timeSlotEnabled;

  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _initializeSelections();
  }

  void _initializeSelections() {
    final bookingData = ref.read(bookingProvider);
    final savedDateTime = bookingData.taskSchedule;

    if (savedDateTime != null) {
      selectedDateIndex = dates.indexWhere((date) =>
          date.year == savedDateTime.year &&
          date.month == savedDateTime.month &&
          date.day == savedDateTime.day);

      if (selectedDateIndex < 0) selectedDateIndex = 0;

      final formattedTime =
          _formatTimeForMatching(savedDateTime.hour, savedDateTime.minute);
      selectedTimeIndex = timeSlots.indexWhere((slot) => slot == formattedTime);

      if (selectedTimeIndex < 0) selectedTimeIndex = -1;
    } else {
      selectedDateIndex = 0;
      selectedTimeIndex = -1;
    }
    timeSlotEnabled = _updateTimeSlotStates();
  }

  String _formatTimeForMatching(int hour, int minute) {
    int displayHour = hour;
    final String period = hour >= 12 ? 'PM' : 'AM';

    if (hour > 12) {
      displayHour = hour - 12;
    } else if (hour == 0) {
      displayHour = 12;
    }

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
        if (slotTime.isBefore(now) ||
            (slotTime.hour == now.hour && slotTime.day == now.day)) {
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

  Future<void> _onProceed() async {
    if (selectedTimeIndex < 0) return;

    final selectedTime = timeSlots[selectedTimeIndex];
    final selectedDate = dates[selectedDateIndex];

    // Parse the selected time - Fix parsing logic for "02:00 PM" format
    final timeParts = selectedTime.split(' '); // Split into "02:00" and "PM"
    final timeComponents =
        timeParts[0].split(':'); // Split "02:00" into "02" and "00"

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

    // If in reschedule mode, handle reschedule API call
    if (widget.isRescheduling) {
      _isLoadingNotifier.value = true;

      try {
        final currentTime = DateTime.now();

        if (scheduledDateTime.isBefore(currentTime)) {
          _showErrorMessage('New schedule time must be in the future');
          return;
        }

        // Check if the current schedule time is less than 3 hours away
        if (widget.currentScheduleTime != null) {
          final difference =
              widget.currentScheduleTime!.difference(currentTime);
          if (difference.inHours < 3) {
            _showErrorMessage(
                'You cannot reschedule a task less than 3 hours before the service start time.');
            _isLoadingNotifier.value = false;
            return;
          }
        }

        if (widget.currentScheduleTime != null &&
            scheduledDateTime.isAtSameMomentAs(widget.currentScheduleTime!)) {
          _showErrorMessage('Please select a different time to reschedule');
          return;
        }

        if (widget.bookingId != null) {
          final rescheduleResult =
              await ref.read(taskRepositoryProvider).rescheduleBookingApi(
                    bookingId: widget.bookingId!,
                    newScheduleSlot: scheduledDateTime,
                  );

          rescheduleResult.fold(
            (failure) {
              _showErrorMessage('Failed to reschedule: ${failure.message}');
            },
            (success) {
              if (success.success == true) {
                ref.invalidate(bookingConfirmedProvider(widget.bookingId!));
                _showSuccessMessage('Task rescheduled successfully!');
                if (mounted) {
                  Navigator.pop(context, {'rescheduled': true});
                }
              } else {
                _showErrorMessage(
                    success.message ?? 'Failed to reschedule the task');
              }
            },
          );
        }
      } catch (e) {
        _showErrorMessage('An error occurred: ${e.toString()}');
      } finally {
        if (mounted) {
          _isLoadingNotifier.value = false;
        }
      }
    } else {
      ref.read(bookingProvider.notifier).updateTaskSchedule(scheduledDateTime);
      Navigator.pop(context, {
        'date': selectedDate,
        'time': selectedTime,
        'dateTime': scheduledDateTime,
      });
    }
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

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _getFormattedMonth(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              controller: widget.scrollController,
              padding: const EdgeInsets.all(16.0),
              children: [
                SymmetricPadding(
                  vertical: 8,
                  horizontal: 0,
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
                        height: (MediaQuery.of(context).size.width * 0.2)
                                .clamp(75.0, 95.0) +
                            16, // Height equals itemSize + padding
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: dates.length,
                          itemBuilder: (context, index) {
                            final date = dates[index];
                            final isSelected = index == selectedDateIndex;
                            final screenWidth =
                                MediaQuery.of(context).size.width;
                            // Calculate square size based on screen dimensions
                            final itemSize = (screenWidth * 0.2)
                                .clamp(75.0, 95.0); // 20% of screen width
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 8),
                              child: Tooltip(
                                message: _getFormattedMonth(date),
                                child: InkWell(
                                  onTap: () => _onDateSelected(index),
                                  child: Container(
                                    width: itemSize, // Square width
                                    height:
                                        itemSize, // Square height - exactly same as width
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : const Color(0xFFEBEBEB),
                                      ),
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${date.day}',
                                          style: appTextTheme.titleMedium
                                              ?.copyWith(
                                            color: isSelected
                                                ? Colors.white
                                                : AppColors.secondary,
                                          ),
                                        ),
                                        SizedBox(height: itemSize * 0.1),
                                        Text(
                                          _getDayName(date.weekday),
                                          style:
                                              appTextTheme.titleSmall?.copyWith(
                                            color: isSelected
                                                ? Colors.white
                                                : const Color(0xffCACACA),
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
                      const Divider(color: AppColors.secondary),
                      verticalSpaceMedium,
                      Text(
                        'Select task start time',
                        style: appTextTheme.titleMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      verticalSpaceMedium,
                      Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.4,
                        ),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const BouncingScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 8,
                            childAspectRatio: 2,
                          ),
                          itemCount: timeSlots.length,
                          itemBuilder: (context, index) {
                            final isEnabled = timeSlotEnabled[index];
                            final isSelected = index == selectedTimeIndex;
                            return InkWell(
                              onTap: isEnabled
                                  ? () => _onTimeSelected(index)
                                  : null,
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : const Color(0xFFEBEBEB),
                                  ),
                                  color: !isEnabled
                                      ? Colors.grey.withOpacity(0.3)
                                      : isSelected
                                          ? AppColors.primary.withOpacity(0.1)
                                          : Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    timeSlots[index],
                                    style: appTextTheme.titleSmall?.copyWith(
                                      color: !isEnabled
                                          ? Colors.grey.withOpacity(0.7)
                                          : isSelected
                                              ? AppColors.primary
                                              : Colors.black54,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      // Add padding at the bottom to ensure content doesn't get hidden behind the button
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Fixed bottom button
          SymmetricPadding(
            vertical: 24,
            child: SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                  valueListenable: _isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: (selectedTimeIndex >= 0 && !isLoading)
                          ? _onProceed
                          : null,
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.0,
                              ),
                            )
                          : Text(
                              widget.isRescheduling
                                  ? 'Reschedule Task'
                                  : 'Proceed',
                              style: appTextTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                    );
                  }),
            ),
          ),
        ],
      ),
    );
  }
}

class TaskScheduleContentWeb extends ConsumerStatefulWidget {
  const TaskScheduleContentWeb({
    required this.scrollController,
    this.isRescheduling = false,
    this.bookingId,
    this.currentScheduleTime,
    super.key,
  });

  final ScrollController scrollController;
  final bool isRescheduling;
  final int? bookingId;
  final DateTime? currentScheduleTime;

  @override
  ConsumerState<TaskScheduleContentWeb> createState() =>
      _TaskScheduleContentWebState();
}

class _TaskScheduleContentWebState
    extends ConsumerState<TaskScheduleContentWeb> {
  late final DateTime now = DateTime.now();
  late final List<String> timeSlots = _generateTimeSlots();
  late final List<DateTime> dates = _generateDates();

  late int selectedDateIndex;
  late int selectedTimeIndex;
  late List<bool> timeSlotEnabled;

  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _initializeSelections();
  }

  void _initializeSelections() {
    final bookingData = ref.read(bookingProvider);
    final savedDateTime = bookingData.taskSchedule;

    if (savedDateTime != null) {
      selectedDateIndex = dates.indexWhere((date) =>
          date.year == savedDateTime.year &&
          date.month == savedDateTime.month &&
          date.day == savedDateTime.day);

      if (selectedDateIndex < 0) selectedDateIndex = 0;

      final formattedTime =
          _formatTimeForMatching(savedDateTime.hour, savedDateTime.minute);
      selectedTimeIndex = timeSlots.indexWhere((slot) => slot == formattedTime);

      if (selectedTimeIndex < 0) selectedTimeIndex = -1;
    } else {
      selectedDateIndex = 0;
      selectedTimeIndex = -1;
    }
    timeSlotEnabled = _updateTimeSlotStates();
  }

  String _formatTimeForMatching(int hour, int minute) {
    int displayHour = hour;
    final String period = hour >= 12 ? 'PM' : 'AM';

    if (hour > 12) {
      displayHour = hour - 12;
    } else if (hour == 0) {
      displayHour = 12;
    }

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
        if (slotTime.isBefore(now) ||
            (slotTime.hour == now.hour && slotTime.day == now.day)) {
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

  Future<void> _onProceed() async {
    if (selectedTimeIndex < 0) return;

    final selectedTime = timeSlots[selectedTimeIndex];
    final selectedDate = dates[selectedDateIndex];

    // Parse the selected time - Fix parsing logic for "02:00 PM" format
    final timeParts = selectedTime.split(' '); // Split into "02:00" and "PM"
    final timeComponents =
        timeParts[0].split(':'); // Split "02:00" into "02" and "00"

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

    // If in reschedule mode, handle reschedule API call
    if (widget.isRescheduling) {
      _isLoadingNotifier.value = true;

      try {
        final currentTime = DateTime.now();

        if (scheduledDateTime.isBefore(currentTime)) {
          _showErrorMessage('New schedule time must be in the future');
          return;
        }

        // Check if the current schedule time is less than 3 hours away
        if (widget.currentScheduleTime != null) {
          final difference =
              widget.currentScheduleTime!.difference(currentTime);
          if (difference.inHours < 3) {
            _showErrorMessage(
                'You cannot reschedule a task less than 3 hours before the service start time.');
            _isLoadingNotifier.value = false;
            return;
          }
        }

        if (widget.currentScheduleTime != null &&
            scheduledDateTime.isAtSameMomentAs(widget.currentScheduleTime!)) {
          _showErrorMessage('Please select a different time to reschedule');
          return;
        }

        if (widget.bookingId != null) {
          final rescheduleResult =
              await ref.read(taskRepositoryProvider).rescheduleBookingApi(
                    bookingId: widget.bookingId!,
                    newScheduleSlot: scheduledDateTime,
                  );

          rescheduleResult.fold(
            (failure) {
              _showErrorMessage('Failed to reschedule: ${failure.message}');
            },
            (success) {
              if (success.success == true) {
                ref.invalidate(bookingConfirmedProvider(widget.bookingId!));
                _showSuccessMessage('Task rescheduled successfully!');
                if (mounted) {
                  Navigator.pop(context, {'rescheduled': true});
                }
              } else {
                _showErrorMessage(
                    success.message ?? 'Failed to reschedule the task');
              }
            },
          );
        }
      } catch (e) {
        _showErrorMessage('An error occurred: ${e.toString()}');
      } finally {
        if (mounted) {
          _isLoadingNotifier.value = false;
        }
      }
    } else {
      ref.read(bookingProvider.notifier).updateTaskSchedule(scheduledDateTime);
      Navigator.pop(context, {
        'date': selectedDate,
        'time': selectedTime,
        'dateTime': scheduledDateTime,
      });
    }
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

  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String _getFormattedMonth(DateTime date) {
    return DateFormat('MMMM yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              controller: widget.scrollController,
              padding: const EdgeInsets.all(16.0),
              children: [
                SymmetricPadding(
                  vertical: 8,
                  horizontal: 0,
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
                        height: MediaQuery.of(context).size.height * 0.11,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: dates.length,
                          itemBuilder: (context, index) {
                            final date = dates[index];
                            final isSelected = index == selectedDateIndex;
                            final screenWidth =
                                MediaQuery.of(context).size.width;
                            // Calculate square size based on screen dimensions
                            final itemSize = (screenWidth * 0.1)
                                .clamp(75.0, 95.0); // 20% of screen width
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 8),
                              child: Tooltip(
                                message: _getFormattedMonth(date),
                                child: InkWell(
                                  onTap: () => _onDateSelected(index),
                                  child: Container(
                                    width: itemSize, // Square width
                                    height:
                                        itemSize, // Square height - exactly same as width
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primary
                                            : const Color(0xFFEBEBEB),
                                      ),
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          '${date.day}',
                                          style: appTextTheme.titleMedium
                                              ?.copyWith(
                                            color: isSelected
                                                ? Colors.white
                                                : AppColors.secondary,
                                          ),
                                        ),
                                        SizedBox(height: itemSize * 0.1),
                                        Text(
                                          _getDayName(date.weekday),
                                          style:
                                              appTextTheme.titleSmall?.copyWith(
                                            color: isSelected
                                                ? Colors.white
                                                : const Color(0xffCACACA),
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
                      const Divider(color: AppColors.secondary),
                      verticalSpaceMedium,
                      Text(
                        'Select task start time',
                        style: appTextTheme.titleMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      verticalSpaceMedium,
                      Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.4,
                        ),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const BouncingScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 8,
                            childAspectRatio: 2,
                          ),
                          itemCount: timeSlots.length,
                          itemBuilder: (context, index) {
                            final isEnabled = timeSlotEnabled[index];
                            final isSelected = index == selectedTimeIndex;
                            return InkWell(
                              onTap: isEnabled
                                  ? () => _onTimeSelected(index)
                                  : null,
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : const Color(0xFFEBEBEB),
                                  ),
                                  color: !isEnabled
                                      ? Colors.grey.withOpacity(0.3)
                                      : isSelected
                                          ? AppColors.primary.withOpacity(0.1)
                                          : Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    timeSlots[index],
                                    style: appTextTheme.titleSmall?.copyWith(
                                      color: !isEnabled
                                          ? Colors.grey.withOpacity(0.7)
                                          : isSelected
                                              ? AppColors.primary
                                              : Colors.black54,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      // Add padding at the bottom to ensure content doesn't get hidden behind the button
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Fixed bottom button
          SymmetricPadding(
            vertical: 24,
            child: SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                  valueListenable: _isLoadingNotifier,
                  builder: (context, isLoading, _) {
                    return ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: (selectedTimeIndex >= 0 && !isLoading)
                          ? _onProceed
                          : null,
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.0,
                              ),
                            )
                          : Text(
                              widget.isRescheduling
                                  ? 'Reschedule Task'
                                  : 'Proceed',
                              style: appTextTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                    );
                  }),
            ),
          ),
        ],
      ),
    );
  }
}
