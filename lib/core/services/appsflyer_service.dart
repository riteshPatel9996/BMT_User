import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:bookmytask/core/config/config.dart';

class AppsFlyerService {
  static AppsflyerSdk? _appsflyerSdk;
  static String? _referralCode;
  static Function(String)? _onReferralReceived;
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    try {
      final AppsFlyerOptions appsFlyerOptions = AppsFlyerOptions(
        afDevKey: Config.appsFlyerDevKey,
        appId: Config.appsFlyerAppId,
        showDebug: kDebugMode, // Show debug logs in development
        timeToWaitForATTUserAuthorization: 60,
      );

      _appsflyerSdk = AppsflyerSdk(appsFlyerOptions);

      // Initialize the SDK
      await _appsflyerSdk!.initSdk(
        registerConversionDataCallback: true,
        registerOnAppOpenAttributionCallback: true,
        registerOnDeepLinkingCallback: true,
      );

      // Listen for deep links
      _setupDeepLinkListener();
      
      // Listen for conversion data (first install attribution)
      _setupConversionDataListener();

      _isInitialized = true;
      debugPrint('AppsFlyer SDK initialized successfully');
    } catch (e) {
      debugPrint('Error initializing AppsFlyer SDK: $e');
      _isInitialized = true; // Mark as initialized to prevent retry loops
    }
  }

  static void _setupDeepLinkListener() {
    if (_appsflyerSdk == null) return;
    
    _appsflyerSdk!.onDeepLinking((dynamic dp) {
      debugPrint('AppsFlyer Deep Link Result: ${dp.toString()}');
      
      // Ensure dp is a DeepLinkResult before processing
      if (dp is DeepLinkResult) {
        switch (dp.status) {
          case Status.FOUND:
            debugPrint('Deep link found: ${dp.deepLink?.toString()}');
            _handleDeepLink(dp.deepLink);
            break;
          case Status.NOT_FOUND:
            debugPrint('Deep link not found');
            break;
          case Status.ERROR:
            debugPrint('Deep link error: ${dp.error}');
            break;
          case Status.PARSE_ERROR:
            debugPrint('Deep link parse error: ${dp.error}');
            break;
        }
      }
    });
  }

  static void _setupConversionDataListener() {
    if (_appsflyerSdk == null) return;
    
    _appsflyerSdk!.onInstallConversionData((dynamic installData) {
      debugPrint('AppsFlyer Install Data: $installData');
      
      // Ensure installData is a Map before processing
      if (installData is Map<String, dynamic>) {
        // Handle first install referral
        if (installData['is_first_launch'] == true) {
          final String? referralCode = installData['referral_code'];
          if (referralCode != null) {
            _handleReferralCode(referralCode, isFirstInstall: true);
          }
        }
      }
    });
  }

  static void _handleDeepLink(DeepLink? deepLink) {
    if (deepLink == null) return;

    // Extract referral code from deep link
    final Map<String, dynamic>? clickEvent = deepLink.clickEvent;
    
    // Handle both OneLink and direct URI scheme parameters
    String? referralCode;
    
    if (clickEvent != null) {
      // Try OneLink format first
      if (clickEvent.containsKey('referral_code')) {
        referralCode = clickEvent['referral_code'];
      }
      // Also check for direct URI parameters
      else if (clickEvent.containsKey('af_dp')) {
        final String? directLink = clickEvent['af_dp'];
        if (directLink != null && directLink.contains('referral_code=')) {
          final uri = Uri.parse(directLink);
          referralCode = uri.queryParameters['referral_code'];
        }
      }
      // Check deep link value for direct scheme
      else if (clickEvent.containsKey('deep_link_value')) {
        final String? deepLinkValue = clickEvent['deep_link_value'];
        if (deepLinkValue == 'referral') {
          referralCode = clickEvent['referral_code'];
        }
      }
    }
    
    if (referralCode != null) {
      _handleReferralCode(referralCode);
    } else {
      debugPrint('No referral code found in deep link');
    }
  }

  static void _handleReferralCode(String referralCode, {bool isFirstInstall = false}) {
    _referralCode = referralCode;
    debugPrint('Referral code ${isFirstInstall ? '(first install)' : ''}: $_referralCode');
    
    // Call the callback if registered
    if (_onReferralReceived != null) {
      _onReferralReceived!(referralCode);
    }
    
    // Log the referral event
    logEvent('referral_received', {
      'referral_code': referralCode,
      'is_first_install': isFirstInstall,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // Set callback for when referral is received
  static void setReferralCallback(Function(String) callback) {
    _onReferralReceived = callback;
  }

  // Create OneLink for sharing
  static String createReferralLink(String referralCode) {
    // For production use - update these values from your AppsFlyer OneLink dashboard
    if (Config.oneLinkTemplateId != "YOUR_TEMPLATE_ID") {
      // Production OneLink
      final String onelink = '${Config.oneLinkeBaseUrl}/${Config.oneLinkTemplateId}';
      return '$onelink?pid=user_referral&c=referral_campaign&referral_code=$referralCode&af_dp=bookmytask://referral&deep_link_value=referral';
    } else {
      // Development/Testing fallback - direct deep link
      if (kDebugMode) {
        debugPrint('⚠️ Using development deep link. Please configure OneLink in production!');
        return 'bookmytask://referral?referral_code=$referralCode&source=user_share';
      } else {
        // Production fallback - basic OneLink format
        final String onelink = '${Config.oneLinkeBaseUrl}/r3f3r4l';
        return '$onelink?pid=user_referral&c=referral_campaign&referral_code=$referralCode&af_dp=bookmytask://referral&deep_link_value=referral';
      }
    }
  }

  // Send referral link via SMS (replaces your existing SMS method)
  static String prepareSmsMessage(String referralCode) {
    final String referralLink = createReferralLink(referralCode);
    return "Hey! Download BookMyTask app using this link: $referralLink";
  }

  // Get current referral code (if user came from referral link)
  static String? getReferralCode() {
    return _referralCode;
  }

  // Clear referral code (after processing)
  static void clearReferralCode() {
    _referralCode = null;
  }

  // Log custom events (bonus feature for tracking)
  static Future<void> logEvent(String eventName, Map<String, dynamic> parameters) async {
    if (!_isInitialized || _appsflyerSdk == null) {
      debugPrint('AppsFlyer: SDK not initialized, skipping event: $eventName');
      return;
    }

    try {
      await _appsflyerSdk!.logEvent(eventName, parameters);
      debugPrint('AppsFlyer event logged: $eventName with params: $parameters');
    } catch (e) {
      debugPrint('Error logging AppsFlyer event: $e');
    }
  }

  // Track app opens and user actions
  static Future<void> trackAppOpen() async {
    await logEvent('app_open', {
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  static Future<void> trackReferralShare(String referralCode) async {
    await logEvent('referral_shared', {
      'referral_code': referralCode,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  static Future<void> trackReferralRedeemed(String referralCode) async {
    await logEvent('referral_redeemed', {
      'referral_code': referralCode,
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // Check if AppsFlyer is available on current platform
  static bool get isAvailable => _isInitialized;

  // Test SDK Integration
  static Future<void> testIntegration() async {
    debugPrint('🧪 Testing AppsFlyer Integration...');
    
    // Test event logging
    await logEvent('test_event', {
      'test_parameter': 'test_value',
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    // Create a test referral link
    final testLink = createReferralLink('TEST123');
    debugPrint('🔗 Test Referral Link: $testLink');
    
    debugPrint('✅ AppsFlyer Integration Test Complete!');
  }
} 