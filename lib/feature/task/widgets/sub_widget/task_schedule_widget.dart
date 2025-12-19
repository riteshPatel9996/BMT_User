import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/services/task_schedule_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../providers/booking_notifier.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TaskScheduleModelSheet extends StatefulWidget {
  const TaskScheduleModelSheet({
    required this.serviceIds,
    this.isRescheduling = false,
    this.bookingId,
    this.currentScheduleTime,
    super.key,
  });

  final List<int> serviceIds;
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
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    if (isDesktopView) {
      return CommonWebModalSheet(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.35,
          height: MediaQuery.of(context).size.height * 0.65,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.white,
          ),
          child: TaskScheduleWebContent(
            serviceIds: widget.serviceIds,
            isRescheduling: widget.isRescheduling,
            bookingId: widget.bookingId,
            currentScheduleTime: widget.currentScheduleTime,
            scrollController: _scrollController,
          ),
        ),
      );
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
                serviceIds: widget.serviceIds,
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
    required this.serviceIds,
    required this.scrollController,
    this.isRescheduling = false,
    this.bookingId,
    this.currentScheduleTime,
    super.key,
  });

  final List<int> serviceIds;
  final ScrollController scrollController;
  final bool isRescheduling;
  final int? bookingId;
  final DateTime? currentScheduleTime;

  @override
  ConsumerState<TaskScheduleContent> createState() =>
      _TaskScheduleContentState();
}

class _TaskScheduleContentState extends ConsumerState<TaskScheduleContent> {
  late final TaskScheduleService _service;
  late final List<DateTime> dates;

  int selectedDateIndex = 0;
  int? selectedTimeIndex;
  List<String> timeSlots = [];
  List<bool> timeSlotAvailable = [];
  List<bool> timeSlotEnabled = [];

  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isCheckingAvailability = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _service = TaskScheduleService(ref);
    dates = _service.generateDates();
    _initializeSelections();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkSlotAvailability();
    });
  }

  void _initializeSelections() {
    DateTime? targetDateTime;

    if (widget.isRescheduling && widget.currentScheduleTime != null) {
      targetDateTime = widget.currentScheduleTime!.toLocal();
    } else {
      final bookingData = ref.read(bookingProvider);
      targetDateTime = bookingData.taskSchedule;
    }

    if (targetDateTime != null) {
      selectedDateIndex = dates.indexWhere((date) =>
          date.year == targetDateTime!.year &&
          date.month == targetDateTime.month &&
          date.day == targetDateTime.day);
      if (selectedDateIndex < 0) selectedDateIndex = 0;
    }
  }

  void _onDateSelected(int index) {
    if (index == selectedDateIndex) return;
    setState(() {
      selectedDateIndex = index;
      selectedTimeIndex = null;
      timeSlots = [];
      timeSlotAvailable = [];
      timeSlotEnabled = [];
    });
    _checkSlotAvailability();
  }

  void _onTimeSelected(int index) {
    if (index >= 0 &&
        index < timeSlotEnabled.length &&
        index < timeSlotAvailable.length &&
        timeSlotEnabled[index] &&
        timeSlotAvailable[index]) {
      setState(() {
        selectedTimeIndex = index;
      });
    }
  }

  Future<void> _checkSlotAvailability() async {
    if (!mounted || _isCheckingAvailability.value) return;
    _isCheckingAvailability.value = true;

    try {
      final selectedDate = dates[selectedDateIndex];
      final availabilityResult = await _service.checkSlotAvailability(
        serviceIds: widget.serviceIds,
        selectedDate: selectedDate,
      );

      if (!mounted) return;

      if (availabilityResult?.data?.timeSlots != null) {
        final apiTimeSlots = availabilityResult!.data!.timeSlots!;
        setState(() {
          timeSlots = _service.convertApiTimeSlotsToDisplay(apiTimeSlots);
          timeSlotAvailable = _service.getSlotAvailability(apiTimeSlots);
          timeSlotEnabled = _service.getEnabledSlots(
            timeSlots: timeSlots,
            selectedDate: selectedDate,
          );
        });

        // Select appropriate time slot
        if (widget.isRescheduling && widget.currentScheduleTime != null) {
          final currentSlotIndex = _service.findCurrentBookingSlotIndex(
            timeSlots: timeSlots,
            currentBookingTime: widget.currentScheduleTime!,
            selectedDate: selectedDate,
          );
          if (currentSlotIndex != null && currentSlotIndex < timeSlotAvailable.length) {
            setState(() {
              selectedTimeIndex = currentSlotIndex;
              timeSlotAvailable[currentSlotIndex] = true;
            });
      } else {
            _selectFirstAvailableSlot();
          }
        } else {
          _selectFirstAvailableSlot();
        }
      } else {
          setState(() {
            timeSlots = [];
            timeSlotAvailable = [];
            timeSlotEnabled = [];
          selectedTimeIndex = null;
          });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          timeSlots = [];
          timeSlotAvailable = [];
          timeSlotEnabled = [];
          selectedTimeIndex = null;
        });
      }
    } finally {
      if (mounted) {
        _isCheckingAvailability.value = false;
      }
    }
  }

  void _selectFirstAvailableSlot() {
    final index = _service.findFirstAvailableSlotIndex(
      timeSlotAvailable: timeSlotAvailable,
      timeSlotEnabled: timeSlotEnabled,
    );
    if (index != null) {
      setState(() {
        selectedTimeIndex = index;
      });
    }
  }

  Future<void> _onProceed() async {
    if (selectedTimeIndex == null || timeSlots.isEmpty) return;

    final selectedTime = timeSlots[selectedTimeIndex!];
    final selectedDate = dates[selectedDateIndex];
    final scheduledDateTime = _service.convertDisplayTimeToDateTime(
      displayTime: selectedTime,
      selectedDate: selectedDate,
    );

    if (widget.isRescheduling) {
      _isLoadingNotifier.value = true;
      try {
        final success = await _service.rescheduleBooking(
                    bookingId: widget.bookingId!,
                    newScheduleSlot: scheduledDateTime,
          currentScheduleTime: widget.currentScheduleTime,
        );
        if (success && mounted) {
                  Navigator.pop(context, {'rescheduled': true});
                }
      } finally {
        if (mounted) {
          _isLoadingNotifier.value = false;
        }
      }
    } else {
      _service.saveSchedule(scheduledDateTime);
      if (mounted) {
      Navigator.pop(context, {
        'date': selectedDate,
        'time': selectedTime,
        'dateTime': scheduledDateTime,
      });
    }
  }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Select your preferred date',
                            style: appTextTheme.titleMedium?.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          kIsWeb ? const SizedBox.shrink() : InkWell(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: const Icon(
                              Icons.cancel,
                              color: AppColors.secondary,
                              size: 30,
                            ),
                          ),
                        ],
                      ),
                      verticalSpaceMedium,
                      // Date selector
                      SizedBox(
                        height: (MediaQuery.of(context).size.width * 0.2)
                                .clamp(75.0, 95.0) +
                            16, // Height equals itemSize + padding
                        child: ListView.builder(
                          clipBehavior: Clip.none,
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
                                message: _service.getFormattedMonth(date),
                                child: ValueListenableBuilder<bool>(
                                  valueListenable: _isCheckingAvailability,
                                  builder:
                                      (context, isCheckingAvailability, _) {
                                    return Opacity(
                                      opacity:
                                          isCheckingAvailability && !isSelected
                                              ? 0.5
                                              : 1.0,
                                      child: InkWell(
                                        onTap: isCheckingAvailability
                                            ? null
                                            : () => _onDateSelected(index),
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
                                            borderRadius:
                                                BorderRadius.circular(8),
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
                                                _service.getDayName(date.weekday),
                                                style: appTextTheme.titleSmall
                                                    ?.copyWith(
                                                  color: isSelected
                                                      ? Colors.white
                                                      : const Color(0xffCACACA),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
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
                      // Show loading indicator when checking availability
                      Container(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.4,
                        ),
                        child: ValueListenableBuilder<bool>(
                          valueListenable: _isCheckingAvailability,
                          builder: (context, isCheckingAvailability, _) {
                            if (isCheckingAvailability) {
                              // Show loading indicator when checking availability
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      width: 32,
                                      height: 32,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 3,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    verticalSpaceRegular,
                                    Text(
                                      'Checking slot availability...',
                                      style: appTextTheme.bodyMedium?.copyWith(
                                        color: AppColors.secondary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            } else if (timeSlots.isEmpty) {
                              // Show "no slots available" only after loading is complete
                              return Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Whoops!',
                                      style: appTextTheme.titleMedium?.copyWith(
                                        color: AppColors.primary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    verticalSpaceRegular,
                                    Text(
                                      'Looks like there are no taskman available on this day.',
                                      style: appTextTheme.headlineSmall?.copyWith(
                                        color: Colors.grey[600],
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            } else {
                              // Show time slots grid
                              return GridView.builder(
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
                                  final isAvailable = timeSlotAvailable[index];
                                  final isSelected = index == selectedTimeIndex;
                                  final canSelect = isEnabled && isAvailable;

                                  return Tooltip(
                                    message: !isAvailable
                                        ? 'This slot is not available or already booked. Please choose a different time.'
                                        : '',
                                    child: InkWell(
                                      onTap: canSelect
                                          ? () => _onTimeSelected(index)
                                          : null,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: isSelected
                                                ? AppColors.primary
                                                : const Color(0xFFEBEBEB),
                                          ),
                                          color: !canSelect
                                              ? Colors.grey.withOpacity(0.3)
                                              : isSelected
                                                  ? AppColors.primary
                                                      .withOpacity(0.1)
                                                  : Colors.white,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Center(
                                          child: Text(
                                            timeSlots[index],
                                            style: appTextTheme.titleSmall
                                                ?.copyWith(
                                              color: !canSelect
                                                  ? Colors.grey.withOpacity(0.7)
                                                  : isSelected
                                                      ? AppColors.primary
                                                      : Colors.black54,
                                              fontSize: kIsWeb ? 14 : 14.sp,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              );
                            }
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
                      onPressed: (selectedTimeIndex != null &&
                              selectedTimeIndex! < timeSlotAvailable.length &&
                              timeSlotAvailable[selectedTimeIndex!] &&
                              !isLoading &&
                              timeSlots.isNotEmpty)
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

// New Web-specific widget
class TaskScheduleWebContent extends ConsumerStatefulWidget {
  const TaskScheduleWebContent({
    required this.serviceIds,
    required this.scrollController,
    this.isRescheduling = false,
    this.bookingId,
    this.currentScheduleTime,
    super.key,
  });

  final List<int> serviceIds;
  final ScrollController scrollController;
  final bool isRescheduling;
  final int? bookingId;
  final DateTime? currentScheduleTime;

  @override
  ConsumerState<TaskScheduleWebContent> createState() =>
      _TaskScheduleWebContentState();
}

class _TaskScheduleWebContentState
    extends ConsumerState<TaskScheduleWebContent> {
  late final TaskScheduleService _service;
  late final List<DateTime> dates;

  int selectedDateIndex = 0;
  int? selectedTimeIndex;
  List<String> timeSlots = [];
  List<bool> timeSlotAvailable = [];
  List<bool> timeSlotEnabled = [];

  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isCheckingAvailability = ValueNotifier<bool>(false);
  int? _animatingDateIndex;

  @override
  void initState() {
    super.initState();
    _service = TaskScheduleService(ref);
    dates = _service.generateDates();
    _initializeSelections();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkSlotAvailability();
    });
  }

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    _isCheckingAvailability.dispose();
    super.dispose();
  }

  void _initializeSelections() {
    DateTime? targetDateTime;

    if (widget.isRescheduling && widget.currentScheduleTime != null) {
      targetDateTime = widget.currentScheduleTime!.toLocal();
    } else {
      final bookingData = ref.read(bookingProvider);
      targetDateTime = bookingData.taskSchedule;
    }

    if (targetDateTime != null) {
      selectedDateIndex = dates.indexWhere((date) =>
          date.year == targetDateTime!.year &&
          date.month == targetDateTime.month &&
          date.day == targetDateTime.day);
      if (selectedDateIndex < 0) selectedDateIndex = 0;
    }
  }

  void _onDateSelected(int index) {
    if (index == selectedDateIndex) return;
    setState(() {
      _animatingDateIndex = index;
      selectedDateIndex = index;
      selectedTimeIndex = null;
      timeSlots = [];
      timeSlotAvailable = [];
      timeSlotEnabled = [];
    });
    _checkSlotAvailability();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _animatingDateIndex = null;
        });
      }
    });
  }

  void _onTimeSelected(int index) {
    if (index >= 0 &&
        index < timeSlotEnabled.length &&
        index < timeSlotAvailable.length &&
        timeSlotEnabled[index] &&
        timeSlotAvailable[index]) {
      setState(() {
        selectedTimeIndex = index;
      });
    }
  }

  Future<void> _checkSlotAvailability() async {
    if (!mounted || _isCheckingAvailability.value) return;
    _isCheckingAvailability.value = true;

    try {
      final selectedDate = dates[selectedDateIndex];
      final availabilityResult = await _service.checkSlotAvailability(
        serviceIds: widget.serviceIds,
        selectedDate: selectedDate,
      );

      if (!mounted) return;

      if (availabilityResult?.data?.timeSlots != null) {
        final apiTimeSlots = availabilityResult!.data!.timeSlots!;
        setState(() {
          timeSlots = _service.convertApiTimeSlotsToDisplay(apiTimeSlots);
          timeSlotAvailable = _service.getSlotAvailability(apiTimeSlots);
          timeSlotEnabled = _service.getEnabledSlots(
            timeSlots: timeSlots,
            selectedDate: selectedDate,
          );
        });

        // Select appropriate time slot
        if (widget.isRescheduling && widget.currentScheduleTime != null) {
          final currentSlotIndex = _service.findCurrentBookingSlotIndex(
            timeSlots: timeSlots,
            currentBookingTime: widget.currentScheduleTime!,
            selectedDate: selectedDate,
          );
          if (currentSlotIndex != null && currentSlotIndex < timeSlotAvailable.length) {
            setState(() {
              selectedTimeIndex = currentSlotIndex;
              timeSlotAvailable[currentSlotIndex] = true;
            });
      } else {
            _selectFirstAvailableSlot();
          }
        } else {
          _selectFirstAvailableSlot();
        }
      } else {
          setState(() {
            timeSlots = [];
            timeSlotAvailable = [];
            timeSlotEnabled = [];
          selectedTimeIndex = null;
          });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          timeSlots = [];
          timeSlotAvailable = [];
          timeSlotEnabled = [];
          selectedTimeIndex = null;
        });
      }
    } finally {
      if (mounted) {
        _isCheckingAvailability.value = false;
      }
    }
  }

  void _selectFirstAvailableSlot() {
    final index = _service.findFirstAvailableSlotIndex(
      timeSlotAvailable: timeSlotAvailable,
      timeSlotEnabled: timeSlotEnabled,
    );
    if (index != null) {
      setState(() {
        selectedTimeIndex = index;
      });
    }
  }

  Future<void> _onProceed() async {
    if (selectedTimeIndex == null || timeSlots.isEmpty) return;

    final selectedTime = timeSlots[selectedTimeIndex!];
    final selectedDate = dates[selectedDateIndex];
    final scheduledDateTime = _service.convertDisplayTimeToDateTime(
      displayTime: selectedTime,
      selectedDate: selectedDate,
    );

    if (widget.isRescheduling) {
      _isLoadingNotifier.value = true;
      try {
        final success = await _service.rescheduleBooking(
                    bookingId: widget.bookingId!,
                    newScheduleSlot: scheduledDateTime,
          currentScheduleTime: widget.currentScheduleTime,
        );
        if (success && mounted) {
                  Navigator.pop(context, {'rescheduled': true});
                }
      } finally {
        if (mounted) {
          _isLoadingNotifier.value = false;
        }
      }
    } else {
      _service.saveSchedule(scheduledDateTime);
      if (mounted) {
      Navigator.pop(context, {
        'date': selectedDate,
        'time': selectedTime,
        'dateTime': scheduledDateTime,
      });
    }
  }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select your preferred date',
          style: appTextTheme.displayMedium
              ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 24 : 24.sp),
        ),
        verticalSpaceMedium,
        // Date selector
        SizedBox(
          height: 85,
          child: ListView.builder(
            clipBehavior: Clip.none,
            scrollDirection: Axis.horizontal,
            itemCount: dates.length,
            itemBuilder: (context, index) {
              final date = dates[index];
              final isSelected = index == selectedDateIndex;
              final isAnimating = _animatingDateIndex == index;

              return ValueListenableBuilder<bool>(
                valueListenable: _isCheckingAvailability,
                builder: (context, isCheckingAvailability, _) {
                  return Container(
                    width: 71,
                    margin: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 5,
                    ),
                    child: Opacity(
                      opacity:
                          isCheckingAvailability && !isSelected ? 0.5 : 1.0,
                      child: InkWell(
                        onTap: isCheckingAvailability
                            ? null
                            : () => _onDateSelected(index),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : const Color(0xFFEBEBEB),
                              width: 1,
                            ),
                            color:
                                isSelected ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              if (isSelected)
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${date.day}',
                                style: appTextTheme.titleMedium?.copyWith(
                                  fontSize: kIsWeb ? 24 : 24.sp,
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.secondary,
                                ),
                              ),
                              verticalSpaceSmall,
                              Text(
                                _service.getDayName(date.weekday),
                                style: appTextTheme.headlineSmall?.copyWith(
                                  fontSize: kIsWeb ? 14 : 14.sp,
                                  fontWeight: FontWeight.w500,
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
              )
                  .animate(
                    onPlay: (controller) => controller.loop(count: 1),
                  )
                  .scaleXY(
                    begin: 1,
                    end: 1.02,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                  )
                  .then()
                  .scaleXY(
                    begin: 1.02,
                    end: 1,
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeInCubic,
                  )
                  .animate(
                    target: isAnimating ? 1 : 0,
                  )
                  .moveY(
                    begin: 0,
                    end: -4,
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeOutCubic,
                  )
                  .then()
                  .moveY(
                    begin: -4,
                    end: 0,
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeInCubic,
                  );
            },
          ),
        ),
        verticalSpaceMedium,
        const Divider(
          height: 0,
          color: Color(0xFFEBEBEB),
        ),
        verticalSpaceMedium,
        Text(
          'Select task start time',
          style: appTextTheme.displayMedium
              ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 24 : 24.sp),
        ),
        // Show loading indicator when checking availability
        ValueListenableBuilder<bool>(
          valueListenable: _isCheckingAvailability,
          builder: (context, isChecking, _) {
            if (isChecking) {
              return Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                    horizontalSpaceSmall,
                    Text(
                      'Checking slot availability...',
                      style: appTextTheme.bodySmall?.copyWith(
                        color: AppColors.secondary,
                        fontSize: kIsWeb ? 12 : 12.sp,
                      ),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
        verticalSpaceMedium,
        Expanded(
          child: SingleChildScrollView(
            child: ValueListenableBuilder<bool>(
              valueListenable: _isCheckingAvailability,
              builder: (context, isCheckingAvailability, _) {
                if (isCheckingAvailability) {
                  // Show loading indicator when checking availability
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppColors.primary,
                          ),
                        ),
                        verticalSpaceRegular,
                        Text(
                          'Checking slot availability...',
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: AppColors.secondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                } else if (timeSlots.isEmpty) {
                  // Show "no slots available" only after loading is complete
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Whoops!',
                          style: appTextTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        verticalSpaceRegular,
                        Text(
                          'Looks like there are no taskman available on this day.',
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                } else {
                  // Show time slots grid
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.5,
                    ),
                    itemCount: timeSlots.length,
                    itemBuilder: (context, index) {
                      final isEnabled = timeSlotEnabled[index];
                      final isAvailable = timeSlotAvailable[index];
                      final isSelected = index == selectedTimeIndex;
                      final canSelect = isEnabled && isAvailable;

                      return Tooltip(
                        message: !isAvailable
                            ? 'This slot is not available or already booked. Please choose a different time.'
                            : '',
                        child: InkWell(
                          onTap:
                              canSelect ? () => _onTimeSelected(index) : null,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : const Color(0xFFEBEBEB),
                                width: 1,
                              ),
                              color: !canSelect
                                  ? const Color(0xFFF5F5F5)
                                  : isSelected
                                      ? AppColors.primary.withOpacity(0.1)
                                      : Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                                child: Text(timeSlots[index],
                                    style: appTextTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      fontSize: kIsWeb ? 14 : 14.sp,
                                      color: !canSelect
                                          ? Colors.grey.withOpacity(0.7)
                                          : isSelected
                                              ? AppColors.primary
                                              : AppColors.secondary,
                                    ))),
                          ),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ),
        verticalSpaceMedium,
        SizedBox(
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
                onPressed: (selectedTimeIndex != null &&
                        selectedTimeIndex! < timeSlotAvailable.length &&
                        timeSlotAvailable[selectedTimeIndex!] &&
                        !isLoading &&
                        timeSlots.isNotEmpty)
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
                        widget.isRescheduling ? 'Reschedule Task' : 'Proceed',
                        style: appTextTheme.displayMedium
                            ?.copyWith(color: Colors.white, fontSize: kIsWeb ? 24 : 24.sp),
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}