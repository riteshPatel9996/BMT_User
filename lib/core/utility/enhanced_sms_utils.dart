import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:bookmytask/core/services/appsflyer_service.dart';

class EnhancedSmsUtils {
  
  /// Send SMS with custom message template
  static Future<void> sendCustomSms({
    required String phoneNumber,
    required String referralCode,
    String? userName,
    String? customMessage,
    String? incentive,
  }) async {
    try {
      final String referralLink = AppsFlyerService.createReferralLink(referralCode);
      
      // Build dynamic message based on context
      String messageBody;
      if (customMessage != null) {
        messageBody = customMessage.replaceAll('{link}', referralLink);
      } else {
        messageBody = _buildContextualMessage(referralLink, userName, incentive);
      }
      
      await _launchSms(phoneNumber, messageBody);
      
      // Track SMS sent event
      AppsFlyerService.logEvent('sms_referral_sent', {
        'referral_code': referralCode,
        'has_username': userName != null,
        'has_incentive': incentive != null,
        'message_type': customMessage != null ? 'custom' : 'template',
      });
      
    } catch (e) {
      debugPrint('Error sending SMS: $e');
      rethrow;
    }
  }

  /// Send SMS to multiple contacts
  static Future<void> sendBulkSms({
    required List<String> phoneNumbers,
    required String referralCode,
    String? userName,
    String? incentive,
  }) async {
    final String referralLink = AppsFlyerService.createReferralLink(referralCode);
    final String messageBody = _buildContextualMessage(referralLink, userName, incentive);
    
    for (String phoneNumber in phoneNumbers) {
      try {
        await _launchSms(phoneNumber, messageBody);
        // Small delay between SMS to avoid overwhelming the system
        await Future.delayed(Duration(milliseconds: 500));
      } catch (e) {
        debugPrint('Failed to send SMS to $phoneNumber: $e');
      }
    }
    
    // Track bulk SMS event
    AppsFlyerService.logEvent('bulk_sms_sent', {
      'referral_code': referralCode,
      'contact_count': phoneNumbers.length,
    });
  }

  /// Send SMS with specific reward information
  static Future<void> sendRewardSms({
    required String phoneNumber,
    required String referralCode,
    required String senderReward,
    required String receiverReward,
  }) async {
    final String referralLink = AppsFlyerService.createReferralLink(referralCode);
    
    final String messageBody = """
🎉 Hey! I'm sharing BookMyTask app with you!

✅ You get: $receiverReward when you sign up
✅ I get: $senderReward when you join

Download here: $referralLink

Win-win for both of us! 😊
""";
    
    await _launchSms(phoneNumber, messageBody);
    
    AppsFlyerService.logEvent('reward_sms_sent', {
      'referral_code': referralCode,
      'sender_reward': senderReward,
      'receiver_reward': receiverReward,
    });
  }

  /// Send SMS with app statistics/social proof
  static Future<void> sendSocialProofSms({
    required String phoneNumber,
    required String referralCode,
    int? userCount,
    double? averageRating,
    int? tasksCompleted,
  }) async {
    final String referralLink = AppsFlyerService.createReferralLink(referralCode);
    
    String socialProof = '';
    if (userCount != null) socialProof += '👥 $userCount+ users\n';
    if (averageRating != null) socialProof += '⭐ $averageRating rating\n';
    if (tasksCompleted != null) socialProof += '✅ $tasksCompleted+ tasks completed\n';
    
    final String messageBody = """
Hey! Check out BookMyTask - the app I use for home services:

$socialProof
Download using my link: $referralLink

You'll love it! 😊
""";
    
    await _launchSms(phoneNumber, messageBody);
    
    AppsFlyerService.logEvent('social_proof_sms_sent', {
      'referral_code': referralCode,
      'included_stats': {
        'user_count': userCount != null,
        'rating': averageRating != null,
        'tasks': tasksCompleted != null,
      },
    });
  }

  /// Private helper methods
  static String _buildContextualMessage(String referralLink, String? userName, String? incentive) {
    String greeting = userName != null ? "Hey $userName!" : "Hey!";
    String incentiveText = incentive != null ? "\n\n🎁 Plus, $incentive when you sign up!" : "";
    
    return """
$greeting

I've been using BookMyTask for home services and it's amazing! Thought you'd like it too.

Download here: $referralLink$incentiveText

Enjoy! 😊
""";
  }

  static Future<void> _launchSms(String phoneNumber, String messageBody) async {
    final String cleanPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    final Uri smsUri = Uri.parse('sms:$cleanPhoneNumber?body=${Uri.encodeComponent(messageBody)}');

    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri, mode: LaunchMode.externalApplication);
    } else {
      // Fallback: Open SMS app without message
      final Uri fallbackUri = Uri.parse('sms:$cleanPhoneNumber');
      if (await canLaunchUrl(fallbackUri)) {
        await launchUrl(fallbackUri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch SMS application';
      }
    }
  }

  /// Validate phone number format
  static bool isValidPhoneNumber(String phoneNumber) {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    return cleanNumber.length >= 10 && cleanNumber.length <= 15;
  }

  /// Format phone number for display
  static String formatPhoneNumber(String phoneNumber) {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleanNumber.startsWith('+')) {
      return cleanNumber;
    }
    // Add country code if missing (assuming +1 for US)
    return cleanNumber.startsWith('1') ? '+$cleanNumber' : '+1$cleanNumber';
  }

  /// Get message preview without sending
  static String getMessagePreview({
    required String referralCode,
    String? userName,
    String? customMessage,
    String? incentive,
  }) {
    final String dummyLink = 'https://bookmytask-referral.onelink.me/FV1D/...';
    
    if (customMessage != null) {
      return customMessage.replaceAll('{link}', dummyLink);
    }
    
    return _buildContextualMessage(dummyLink, userName, incentive);
  }
} 