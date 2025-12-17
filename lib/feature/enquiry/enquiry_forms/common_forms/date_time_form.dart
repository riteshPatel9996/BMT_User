import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/app_utiles.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DateTimeForm extends HookWidget {
  const DateTimeForm({
    super.key,
    required this.title,
    required this.dateTime,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
  });

  final String title;
  final ValueNotifier<DateTime?> dateTime;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xfff2f2f2).withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              InkWell(
                onTap: () async {
                  final date = await _pickDateTime(context);
                  if (date != null) {
                    dateTime.value = date;
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.white,
                    border: Border.all(
                      color: dateTime.value != null
                          ? AppColors.primary
                          : AppColors.greyColor2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: dateTime.value != null
                            ? AppColors.primary
                            : AppColors.greyColor2,
                      ),
                      horizontalSpaceSmall,
                      Text(
                        dateTime.value != null
                            ? formatDateTime(dateTime.value!)
                            : 'Select Date time',
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: dateTime.value != null
                              ? AppColors.primary
                              : AppColors.greyColor2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        verticalSpaceRegular,
        EnquiryFormFooter(
          totalSteps: totalSteps,
          currentStep: currentStep,
          onProceed: dateTime.value != null
              ? () {
                  onProceed();
                }
              : null,
        ),
        verticalSpaceRegular,
      ],
    );
  }
}

Future<DateTime?> _pickDateTime(BuildContext context) async {
  final minimumDate = DateTime.now().add(const Duration(days: 1));
  final maximumDate = DateTime.now().add(const Duration(days: 90));
  final date = await showDatePicker(
    context: context,
    initialDate: minimumDate,
    firstDate: minimumDate,
    lastDate: maximumDate,
    builder: (context, child) {
      return Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primary,
            onPrimary: Colors.white,
            onSurface: Colors.black,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
            ),
          ),
        ),
        child: child!,
      );
    },
  );

  if (date == null) return null;

  if (context.mounted) {
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 10, minute: 00),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (time == null) return null;

    return DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  return null;
}
