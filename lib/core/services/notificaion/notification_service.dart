import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../feature/profile/screens/sub_screens/your_booking_and_plan/booking_details.dart';
import '../../../feature/profile/screens/web_profile_card/dialogs/rating_model_sheet.dart';
import 'local_notification_service.dart';
import '../device_info_service.dart';
import '../../../feature/auth/model/login_request.dart';

class FcmNotificationsService {
  final FirebaseMessaging fcm;
  final SharedPreferences prefs;
  final Ref ref;

  FcmNotificationsService(
      {required this.prefs, required this.fcm, required this.ref});

  Future<void> initialize() async {
    try {
      // Don't request permissions on startup - only initialize basic functionality
      await _getFcmToken();
      _setupTokenRefresh();
      handleMessages();
      handleNotificationTap();
      
      if (kDebugMode) {
        print('FCM: Service initialized successfully (without permissions)');
      }
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error initializing service: $e');
      }
    }
  }

  /// Check if notification permissions are already granted
  Future<bool> hasNotificationPermission() async {
    try {
      final settings = await fcm.getNotificationSettings();
      return settings.authorizationStatus == AuthorizationStatus.authorized;
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error checking permission status: $e');
      }
      return false;
    }
  }

  /// Request notification permissions when user is on home page
  Future<bool> requestPermissionsWhenNeeded() async {
    try {
      // First check if we already have permission
      final alreadyHasPermission = await hasNotificationPermission();
      if (alreadyHasPermission) {
        if (kDebugMode) {
          print('FCM: Permission already granted, skipping request');
        }
        return true;
      }
      
      final hasPermission = await requestPermissionsForiOS();
      
      if (hasPermission) {
        // Re-get FCM token after permission is granted
        await _getFcmToken();
        
        if (kDebugMode) {
          print('FCM: Permissions granted and token updated');
        }
      }
      
      return hasPermission;
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error requesting permissions: $e');
      }
      return false;
    }
  }

  /// Get FCM token and store it
  Future<void> _getFcmToken() async {
    try {
      final token = await fcm.getToken();
      if (token != null) {
        DeviceInfoService.instance.setFcmToken(token);
        debugPrint('(FCM) Token obtained: $token');
      }
    } catch (e) {
      debugPrint('(FCM) Error getting token: $e');
    }
  }

  /// Setup token refresh listener
  void _setupTokenRefresh() {
    fcm.onTokenRefresh.listen((token) {
      DeviceInfoService.instance.setFcmToken(token);
      debugPrint('(FCM) Token refreshed: $token');
      
      // Call refresh token API if user is logged in
      final userId = prefs.getString('user_id');
      if (userId != null) {
        _callRefreshTokenApi(userId);
      }
    });
  }

  /// Call refresh token API
  Future<void> _callRefreshTokenApi(String userId) async {
    try {
      final deviceInfoService = DeviceInfoService.instance;
      final installationId = await deviceInfoService.getInstallationId();
      final fcmToken = deviceInfoService.getFcmToken() ?? '';
      
      final refreshRequest = LoginApiRequest(
        installationId: installationId,
        platform: deviceInfoService.getPlatform(),
        fcmToken: fcmToken,
        appId: deviceInfoService.getAppId(),
        appVersion: deviceInfoService.getAppVersion(),
        osVersion: await deviceInfoService.getOsVersion(),
        deviceModel: await deviceInfoService.getDeviceModel(),
        locale: deviceInfoService.getLocale(),
        userId: userId,
        userType: 'user',
      );

      // TODO: Call refresh token API when auth repository is available
      if (kDebugMode) {
        print('FCM: Token refreshed for user $userId');
      }
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error in refresh token API: $e');
      }
    }
  }

  /// Request notification permissions (iOS specific)
  Future<bool> requestPermissionsForiOS() async {
    try {
      final settings = await fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        criticalAlert: false,
        provisional: false,
        announcement: false,
      );

      if (Platform.isIOS) {
        await fcm.setForegroundNotificationPresentationOptions(
          alert: true,
          sound: true,
          badge: true,
        );
      }

      if (kDebugMode) {
        print('FCM: Permission status: ${settings.authorizationStatus}');
      }

      return settings.authorizationStatus == AuthorizationStatus.authorized;
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error requesting permissions: $e');
      }
      return false;
    }
  }

  /// Setup message handlers for foreground and background
  Future<void> handleMessages() async {
    FirebaseMessaging.onMessage.listen(recieveAndPerformAction);
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  /// Handle foreground messages
  Future<void> recieveAndPerformAction(RemoteMessage message) async {
    try {
      await ref.read(localNoitifcationServiceProvider).createNotification(message);
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error handling foreground message: $e');
      }
    }
  }

  /// Setup notification tap handlers
  Future<void> handleNotificationTap() async {
    try {
      // Handle initial message if app was opened from notification
      final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        handleMessageTap(initialMessage);
      }

      // Listen for notification taps when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(handleMessageTap);
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error setting up notification tap handlers: $e');
      }
    }
  }

  /// Handle notification tap navigation
  void handleMessageTap(RemoteMessage message) {
    try {
      final data = message.data;
      final type = data['notificationType'];

      switch (type) {
              case "booking_created":
      case "booking_updated":
        final bookingId = data['booking_id'];
        if (bookingId != null) {
          try {
            final intId = int.parse(bookingId.toString());
            Get.to(() => BookingDetailsPage(bookingId: intId));
          } catch (e) {
            if (kDebugMode) {
              print('FCM: Invalid booking ID format: $bookingId');
            }
            Get.snackbar("Error", "Invalid booking information");
          }
        }
        break;

      case "booking_completed":
        final bookingId = data['booking_id'];
        if (bookingId != null) {
          try {
            final intId = int.parse(bookingId.toString());
            Get.to(() => RatingModelSheet(bookingId: intId));
          } catch (e) {
            if (kDebugMode) {
              print('FCM: Invalid booking ID format: $bookingId');
            }
            Get.snackbar("Error", "Invalid booking information");
          }
        }
        break;

        default:
          if (kDebugMode) {
            print('FCM: Unhandled notification type: $type');
          }
          Get.snackbar("Notification", "Unhandled notification type: $type");
      }
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error handling message tap: $e');
      }
    }
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print('FCM: Background message received: ${message.notification?.title}');
  }
}
