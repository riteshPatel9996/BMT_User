import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:bookmytask/core/services/appsflyer_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../theme/text_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class AppUtils {

  static String formatPrice(double? value) {
    if (value == null) return '0';
    if (value == 0) return '0';
    final formatted = value.toStringAsFixed(2);
    if (formatted.endsWith('.00')) {
      return formatted.substring(0, formatted.length - 3);
    } else if (formatted.endsWith('0')) {
      return formatted.substring(0, formatted.length - 1);
    }
    return formatted;
  }

  static String formatDuration(num? duration) {
    if (duration == null || duration <= 0) {
      return '1 hour'; // Default fallback
    }
    
    final durationDouble = duration.toDouble();
    
    if (durationDouble < 1.0) {
      // Convert to minutes
      final minutes = (durationDouble * 60).round();
      return '$minutes min';
    } else {
      // Display as hours with proper pluralization
      final hours = durationDouble.truncate();
      final minutes = ((durationDouble - hours) * 60).round();
      
      if (hours == 0) {
        // Edge case: if hours is 0 but duration >= 1, show minutes
        return '$minutes min';
      } else if (minutes == 0) {
        // Whole hours only
        return hours == 1 ? '1 hour' : '$hours hours';
      } else {
        // Hours and minutes
        final hourText = hours == 1 ? '1 hour' : '$hours hours';
        return '$hourText $minutes min';
      }
    }
  }

  static String formatStatus(String status) {
    if (status == "pending_payment" ||
        status == "payment_completed" ||
        status == "pay_later") {
      return "Booked";
    }
    if (status.isEmpty) return "Booked";
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  static String? emailValidation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }

    return null;
  }

  static String? phoneValidation(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a phone number';
    }

    final phoneNumber = value.trim();
    if (!RegExp(r'^[0-9]{10}$').hasMatch(phoneNumber)) {
      return 'Please enter a valid 10-digit phone number';
    }

    return null;
  }

 
  static String formatPhoneNumber(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      return 'your number';
    }
        String cleanedNumber = phoneNumber.startsWith('+91')
        ? phoneNumber.substring(3)
        : phoneNumber;
    
    return '+91 $cleanedNumber';
  }

  static String simpleFormatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM').format(date);
  }

  static String simpleFormatDateWithYear(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd MMM yyyy').format(date);
  }

  static String formatAddress(AddressModel address) {
    return [
      address.buildingName,
      address.houseFlatFloorNo,
      address.directionsToLocation,
      address.area,
      address.pincode,
    ].where((e) => e != null && e.isNotEmpty).join(', ');
  }

  static String formatScheduleDateTime(DateTime dateTime) {
    try {
      final timeFormat = DateFormat('hh:mm a');
      final dayFormat = DateFormat('E');
      final monthFormat = DateFormat('MMM');

      final formattedTime = timeFormat.format(dateTime);
      final formattedDay = dayFormat.format(dateTime);
      final formattedMonth = monthFormat.format(dateTime);
      final dayNumber = dateTime.day;

      return "$formattedTime | $formattedDay, $formattedMonth $dayNumber";
    } catch (e) {
      final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
      final ampm = dateTime.hour >= 12 ? "PM" : "AM";
      return "${hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')} $ampm | ${dateTime.day}/${dateTime.month}";
    }
  }

  static String formatDateTime(DateTime dateTime) {
    try {
      final timeFormat = DateFormat('HH:mm');
      final weekFormat = DateFormat('E');
      final dateMonthFormat = DateFormat('d MMM');

      final formattedTime = timeFormat.format(dateTime);
      final formattedWeek = weekFormat.format(dateTime);
      final formattedDateMonth = dateMonthFormat.format(dateTime);

      return "$formattedTime, $formattedWeek, $formattedDateMonth";
    } catch (e) {
      // Fallback in case of an error
      return "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}, "
          "${dateTime.weekday}, ${dateTime.day} ${dateTime.month}";
    }
  }

  /// Formats the schedule slot to match the expected API format
  /// Example: "2025-08-19T18:30:00.000+05:30"
  static String? formatScheduleSlot(DateTime? dateTime) {
    if (dateTime == null) return null;

    // Get the timezone offset in hours and minutes
    final offset = dateTime.timeZoneOffset;
    final offsetHours = offset.inHours.abs();
    final offsetMinutes = (offset.inMinutes.abs() % 60);

    // Format the offset string
    final offsetSign = offset.isNegative ? '-' : '+';
    final offsetString =
        '${offsetSign}${offsetHours.toString().padLeft(2, '0')}:${offsetMinutes.toString().padLeft(2, '0')}';

    // Format the date and time
    final year = dateTime.year.toString().padLeft(4, '0');
    final month = dateTime.month.toString().padLeft(2, '0');
    final day = dateTime.day.toString().padLeft(2, '0');
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final second = dateTime.second.toString().padLeft(2, '0');
    final millisecond = dateTime.millisecond.toString().padLeft(3, '0');

    return '$year-$month-${day}T$hour:$minute:$second.$millisecond$offsetString';
  }

  /// Creates a referral link using AppsFlyer OneLink
  static String createReferralLink(String referralCode) {
    try {
      final String referralLink =
          AppsFlyerService.createReferralLink(referralCode);
      debugPrint('Created referral link: $referralLink');

      // Track the referral share event
      AppsFlyerService.trackReferralShare(referralCode);

      return referralLink;
    } catch (e) {
      debugPrint('Error creating referral link: $e');
      // Fallback to basic link
      return 'https://play.google.com/store/apps/details?id=com.bookmytask.app';
    }
  }

  /// Sends SMS with referral link using AppsFlyer OneLink
  static Future<void> sendSmsLink(
      String phoneNumber, String referralCode) async {
    try {
      final String referralLink = createReferralLink(referralCode);
      final String messageBody =
          "Hey! Download BookMyTask app using this link: $referralLink";
      final String cleanPhoneNumber =
          phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      final Uri smsUri = Uri.parse(
          'sms:$cleanPhoneNumber?body=${Uri.encodeComponent(messageBody)}');

      debugPrint('Launching SMS with URI: ${smsUri.toString()}');

      if (await canLaunchUrl(smsUri)) {
        await launchUrl(
          smsUri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        // Fallback: Open SMS app without pre-filled message
        final Uri alternateSmsUri = Uri.parse('sms:$cleanPhoneNumber');
        if (await canLaunchUrl(alternateSmsUri)) {
          await launchUrl(
            alternateSmsUri,
            mode: LaunchMode.externalApplication,
          );
        } else {
          throw 'Could not launch SMS';
        }
      }
    } catch (e) {
      debugPrint('Error sending SMS link: $e');
      rethrow;
    }
  }

  /// Launches SMS app with a message to the specified phone number
  static Future<void> launchSms(String phoneNumber, {String? message}) async {
    try {
      debugPrint('=== SMS Launch Debug ===');
      debugPrint('Original phone number: $phoneNumber');

      final String cleanPhoneNumber =
          phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      debugPrint('Cleaned phone number: $cleanPhoneNumber');

      final Uri smsUri = message != null
          ? Uri.parse(
              'sms:$cleanPhoneNumber?body=${Uri.encodeComponent(message)}')
          : Uri.parse('sms:$cleanPhoneNumber');

      debugPrint('SMS URI: ${smsUri.toString()}');
      debugPrint('SMS URI scheme: ${smsUri.scheme}');
      debugPrint('SMS URI path: ${smsUri.path}');
      debugPrint('SMS URI query: ${smsUri.query}');

      debugPrint('Checking if can launch URL...');
      final canLaunch = await canLaunchUrl(smsUri);
      debugPrint('Can launch URL: $canLaunch');

      if (canLaunch) {
        debugPrint('Launching SMS URL...');
        await launchUrl(
          smsUri,
          mode: LaunchMode.externalApplication,
        );
        debugPrint('SMS URL launched successfully');
      } else {
        debugPrint('Cannot launch SMS URL');
        throw 'Could not launch SMS - URL not supported';
      }
    } catch (e) {
      debugPrint('Error launching SMS: $e');
      debugPrint('Error type: ${e.runtimeType}');
      rethrow;
    }
  }

  /// Launches phone dialer with the specified phone number
  static Future<void> launchPhoneCall(String phoneNumber) async {
    try {
      debugPrint('=== Phone Call Launch Debug ===');
      debugPrint('Original phone number: $phoneNumber');

      final String cleanPhoneNumber =
          phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      debugPrint('Cleaned phone number: $cleanPhoneNumber');

      final Uri phoneUri = Uri.parse('tel:$cleanPhoneNumber');

      debugPrint('Phone URI: ${phoneUri.toString()}');
      debugPrint('Phone URI scheme: ${phoneUri.scheme}');
      debugPrint('Phone URI path: ${phoneUri.path}');

      debugPrint('Checking if can launch URL...');
      final canLaunch = await canLaunchUrl(phoneUri);
      debugPrint('Can launch URL: $canLaunch');

      if (canLaunch) {
        debugPrint('Launching phone URL...');
        await launchUrl(
          phoneUri,
          mode: LaunchMode.externalApplication,
        );
        debugPrint('Phone URL launched successfully');
      } else {
        debugPrint('Cannot launch phone URL');
        throw 'Could not launch phone dialer - URL not supported';
      }
    } catch (e) {
      debugPrint('Error launching phone call: $e');
      debugPrint('Error type: ${e.runtimeType}');
      rethrow;
    }
  }

  String formatDate(DateTime dateTime) {
    return DateFormat('d MMMM').format(dateTime); // Example: 23 June
  }

  static Widget ContainerActionButton({
    required String text,
    required BuildContext context,
    required Function() onPressed,
    bool isLoading = false,
  }) {
    return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(30), topRight: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8.0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
            onPressed: isLoading
                ? null
                : () {
                    onPressed();
                  },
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
                    text,
                    style: appTextTheme.bodyMedium,
                  )));
  }

  static void showCustomDialog({
    required BuildContext context,
    required Widget child,
    double? maxWidth,
    double? maxHeight,
    bool isDismissible = true,
    VoidCallback? onClose,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    showDialog(
      context: context,
      barrierDismissible: isDismissible,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.white,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                constraints: BoxConstraints(
                  maxWidth:
                      maxWidth ?? (screenWidth > 900 ? 600 : screenWidth * 0.9),
                  maxHeight: maxHeight ??
                      (screenWidth > 600 ? 500 : screenWidth * 0.4),
                ),
                child: child,
              ),
              Positioned(
                right: 0,
                top: -40,
                child: GestureDetector(
                  onTap: onClose ?? () => Navigator.of(context).pop(),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.close, size: 24),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

extension SnackbarX on BuildContext {
  void _showCustomSnackbar({
    required String message,
    Color backgroundColor = Colors.black87,
    double maxWidth = 400, // default max width
  }) {
    final isMobile = MediaQuery.of(this).size.width < 600;

    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Container(
          width: isMobile ? double.infinity : maxWidth,
          alignment: isMobile ? Alignment.center : Alignment.centerLeft,
          child: Text(
            message,
            softWrap: true,
            overflow: TextOverflow.visible,
            textAlign: isMobile ? TextAlign.center : TextAlign.left,
          ),
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          left: isMobile ? 16 : (MediaQuery.of(this).size.width - maxWidth) / 2,
          right:
              isMobile ? 16 : (MediaQuery.of(this).size.width - maxWidth) / 2,
          bottom: 20,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 6,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void showSnackbar(String message) {
    _showCustomSnackbar(message: message);
  }

  void showSuccessSnackbar(String message) {
    _showCustomSnackbar(message: message, backgroundColor: Colors.green);
  }

  void showErrorSnackbar(String message) {
    _showCustomSnackbar(message: message, backgroundColor: Colors.red);
  }
}

String formatDateTime(DateTime dateTime) {
  final day = dateTime.day;
  final suffix = _daySuffix(day);
  final month = DateFormat('MMMM').format(dateTime); // Full month name
  final time = DateFormat('hh:mm a').format(dateTime); // 03:30 PM
  return '$day$suffix $month $time';
}

String _daySuffix(int day) {
  if (day >= 11 && day <= 13) return 'th';
  switch (day % 10) {
    case 1:
      return 'st';
    case 2:
      return 'nd';
    case 3:
      return 'rd';
    default:
      return 'th';
  }
}
