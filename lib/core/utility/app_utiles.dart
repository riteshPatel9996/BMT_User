import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../theme/text_theme.dart';
import 'package:url_launcher/url_launcher.dart';

import 'design_utility.dart';

class AppUtils {

  static String formatStatus(String status) {
    if (status == "pending_payment" || status == "payment_completed") {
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



  // static bool emailValidation(String value) {
  //   final validEmail = RegExp(r"^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+");
  //   return validEmail.hasMatch(value);
  // }

  static Future<Uri> createDynamicLink(String referralCode) async {
    final dynamicLinks = FirebaseDynamicLinks.instance;

    final String url = "https://www.bookmytask.com/referral?code=$referralCode";

    final DynamicLinkParameters parameters = DynamicLinkParameters(
      uriPrefix: 'https://bookmytask.page.link',
      link: Uri.parse(url),
      androidParameters: const AndroidParameters(
        packageName: 'com.bookmytask.app',
        minimumVersion: 0,
      ),
      iosParameters: const IOSParameters(
        bundleId: 'com.bookmytask.com',
        minimumVersion: '1.0.1',
        appStoreId: 'your_app_store_id',
      ),
      navigationInfoParameters: const NavigationInfoParameters(
        forcedRedirectEnabled: true,
      ),
      socialMetaTagParameters: SocialMetaTagParameters(
        title: 'BookMyTask App',
        description: 'Download BookMyTask App',
        imageUrl: Uri.parse('https://your-domain.com/preview-image.jpg'),
      ),
    );

    try {
      final shortLink = await dynamicLinks.buildShortLink(parameters,
          shortLinkType: ShortDynamicLinkType.unguessable);
      return shortLink.shortUrl;
    } catch (e) {
      debugPrint('Error creating short link: $e');
      final longLink = await dynamicLinks.buildLink(parameters);
      return longLink;
    }
  }

  static Future<void> sendSmsLink(String phoneNumber, String referralCode) async {
    try {
      final Uri dynamicLink = await createDynamicLink(referralCode);
      final String messageBody = "Hey! Download BookMyTask app using this link: ${dynamicLink.toString()}";
      final String cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
      final Uri smsUri = Uri.parse('sms:$cleanPhoneNumber?body=${Uri.encodeComponent(messageBody)}');

      debugPrint('Launching SMS with URI: ${smsUri.toString()}');

      if (await canLaunchUrl(smsUri)) {
        await launchUrl(
          smsUri,
          mode: LaunchMode.externalApplication,
        );
      } else {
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
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8.0,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
            onPressed: isLoading ? null : () {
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
