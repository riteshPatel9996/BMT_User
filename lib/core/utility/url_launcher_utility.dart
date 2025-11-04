import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UrlLauncherUtility {
  /// Launches a URL in the external browser
  ///
  /// [url] - The URL string to launch
  /// [context] - BuildContext for showing error messages
  /// [errorMessage] - Custom error message to show if launch fails
  static Future<void> launchUrlInBrowser(
    String url,
    BuildContext context, {
    String? errorMessage,
  }) async {
    final uri = Uri.parse(url);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage ?? 'Could not launch URL'),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage ?? 'Error opening URL'),
          ),
        );
      }
    }
  }

  /// Launches Terms of Service URL
  static Future<void> launchTermsOfService(BuildContext context) async {
    const url = 'https://bookmytask.com/terms-of-service';
    await launchUrlInBrowser(
      url,
      context,
      errorMessage: 'Could not launch Terms of Service',
    );
  }

  /// Launches Privacy Policy URL
  static Future<void> launchPrivacyPolicy(BuildContext context) async {
    const url = 'https://bookmytask.com/privacy-policy';
    await launchUrlInBrowser(
      url,
      context,
      errorMessage: 'Could not launch Privacy Policy',
    );
  }

  /// Launches WhatsApp with a specific phone number and optional message
  ///
  /// [phoneNumber] - The phone number to contact (with country code, e.g., +91XXXXXXXXXX)
  /// [message] - Optional message to pre-fill in WhatsApp
  /// [context] - BuildContext for showing error messages
  static Future<void> launchWhatsApp(
    String phoneNumber,
    BuildContext context, {
    String? message,
  }) async {
    // Remove any spaces, dashes, or other formatting from phone number
    final cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // Create WhatsApp URL
    final whatsappUrl = message != null
        ? 'https://wa.me/$cleanPhoneNumber?text=${Uri.encodeComponent(message)}'
        : 'https://wa.me/$cleanPhoneNumber';

    final uri = Uri.parse(whatsappUrl);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('WhatsApp is not installed on this device'),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error opening WhatsApp'),
          ),
        );
      }
    }
  }

  /// Launches WhatsApp for BookMyTask support
  static Future<void> launchBookMyTaskWhatsApp(BuildContext context) async {
    const phoneNumber = '+917506945149'; // BookMyTask support number
    const message = 'Hi! I need help with my BookMyTask booking.';

    await launchWhatsApp(
      phoneNumber,
      context,
      message: message,
    );
  }

  /// Launches phone dialer with a specific phone number
  ///
  /// [phoneNumber] - The phone number to dial (with country code, e.g., +91XXXXXXXXXX)
  /// [context] - BuildContext for showing error messages
  static Future<void> launchPhoneDialer(
    String phoneNumber,
    BuildContext context,
  ) async {
    // Remove any spaces, dashes, or other formatting from phone number
    final cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');

    // Create tel: URL for phone dialer
    final phoneUrl = 'tel:$cleanPhoneNumber';
    final uri = Uri.parse(phoneUrl);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not open phone dialer'),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error opening phone dialer'),
          ),
        );
      }
    }
  }

  /// Launches phone dialer for BookMyTask support
  static Future<void> launchBookMyTaskPhoneCall(BuildContext context) async {
    const phoneNumber = '+91180030005149'; // BookMyTask support number

    await launchPhoneDialer(phoneNumber, context);
  }

  static Future<void> launchStore(BuildContext context,String url) async {
    await launchUrlInBrowser(
      url,
      context,
      errorMessage: 'Could not open Google Play Store',
    );
  }

}
