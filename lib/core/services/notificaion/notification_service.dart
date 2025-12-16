import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get_it/get_it.dart';
import '../../../feature/profile/screens/web_profile_card/dialogs/rating_model_sheet.dart';
import '../../../feature/auth/repository/auth_repository.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/app_router.gr.dart';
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
      _setupTokenRefresh();
      
      // Request permissions automatically at startup (iOS)
      if (Platform.isIOS) {
        // Request notification permissions automatically
        final hasPermission = await requestPermissionsForiOS();
        
        if (hasPermission) {
          if (kDebugMode) {
            print('FCM: Notification permission granted at startup');
          }
        } else {
          if (kDebugMode) {
            print('FCM: Notification permission denied at startup');
          }
        }
        
        // Enable automatic foreground notifications for iOS
        await fcm.setForegroundNotificationPresentationOptions(
          alert: true,
          sound: true,
          badge: true,
        );
        
        // Wait a bit for APNs token to be registered after permission grant
        await Future.delayed(const Duration(milliseconds: 500));
        
        // On iOS, wait for APNs token before getting FCM token
        // Try to get APNs token first, then get FCM token
        try {
          final apnsToken = await fcm.getAPNSToken();
          if (apnsToken != null) {
            if (kDebugMode) {
              print('FCM: APNs token available, getting FCM token');
            }
            await _getFcmToken();
            
            // If user is already logged in, send device info to backend
            final userId = prefs.getString('user_id');
            if (userId != null && userId.isNotEmpty) {
              final fcmToken = DeviceInfoService.instance.getFcmToken();
              if (fcmToken != null && fcmToken.isNotEmpty) {
                if (kDebugMode) {
                  print('FCM: Sending device info to backend after getting token at startup');
                }
                await _callRefreshTokenApi(userId);
              }
            }
          } else {
            if (kDebugMode) {
              print('FCM: APNs token not yet available, will retry when token is set');
            }
            // Set up polling to check for APNs token and get FCM token when available
            _pollForAPNsTokenAndGetFcmToken();
          }
        } catch (e) {
          if (kDebugMode) {
            print('FCM: Error getting APNs token: $e');
          }
          // Set up polling to check for APNs token
          _pollForAPNsTokenAndGetFcmToken();
        }
      } else {
        // Android - get token immediately
        await _getFcmToken();
      }
      
      // IMPORTANT: Check for initial message FIRST (when app opened from terminated state)
      // This must be done before handleMessages() to catch the notification
      handleNotificationTap();
      
      handleMessages();
      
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

  /// Request notification permissions (called automatically at startup)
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
        if (kDebugMode) {
          print('FCM: Permissions granted');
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
  /// On iOS, this will only work if APNs token is already set
  Future<void> _getFcmToken() async {
    try {
      // On iOS, check if APNs token is available first
      if (Platform.isIOS) {
        final apnsToken = await fcm.getAPNSToken();
        if (apnsToken == null) {
          if (kDebugMode) {
            print('FCM: Cannot get FCM token - APNs token not available yet');
          }
          return; // Don't try to get FCM token if APNs token is not set
        }
      }
      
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
      if (userId != null && userId.isNotEmpty) {
        if (kDebugMode) {
          print('FCM: Token refreshed, sending device info to backend for user: $userId');
        }
        _callRefreshTokenApi(userId);
      }
    });
  }
  
  /// Poll for APNs token and get FCM token when available (iOS only)
  void _pollForAPNsTokenAndGetFcmToken() {
    if (!Platform.isIOS) return;
    
    // Retry getting APNs token with exponential backoff
    _retryGetFcmTokenWithBackoff(maxRetries: 10, delaySeconds: 1);
  }
  
  /// Retry getting FCM token with exponential backoff
  Future<void> _retryGetFcmTokenWithBackoff({int maxRetries = 10, int delaySeconds = 1}) async {
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      await Future.delayed(Duration(seconds: delaySeconds * attempt));
      
      try {
        final apnsToken = await fcm.getAPNSToken();
        if (apnsToken != null) {
          if (kDebugMode) {
            print('FCM: APNs token now available (attempt $attempt), getting FCM token');
          }
          await _getFcmToken();
          
          // If user is logged in, send device info to backend
          final userId = prefs.getString('user_id');
          if (userId != null && userId.isNotEmpty) {
            await _callRefreshTokenApi(userId);
          }
          return; // Success, stop retrying
        }
      } catch (e) {
        if (kDebugMode) {
          print('FCM: Retry attempt $attempt failed: $e');
        }
      }
    }
    
    if (kDebugMode) {
      print('FCM: Failed to get APNs token after $maxRetries attempts. Token will be obtained when APNs registration completes.');
    }
  }

  /// Call refresh token API
  Future<void> _callRefreshTokenApi(String userId) async {
    try {
      final deviceInfoService = DeviceInfoService.instance;
      final installationId = await deviceInfoService.getInstallationId();
      final fcmToken = deviceInfoService.getFcmToken() ?? '';
      
      // Don't send empty token to backend
      if (fcmToken.isEmpty) {
        if (kDebugMode) {
          print('FCM: Skipping refresh token API - FCM token is empty');
        }
        return;
      }
      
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

      // Call refresh token API to update backend
      final authRepository = ref.read(authRepositoryProvider);
      final result = await authRepository.refreshTokenApi(refreshRequest);
      
      result.fold(
        (failure) {
          if (kDebugMode) {
            print('FCM: Refresh token API failed: ${failure.message}');
          }
        },
        (success) {
          if (kDebugMode) {
            print('FCM: Token refreshed successfully for user $userId');
          }
        },
      );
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
      // Use local notifications to show foreground messages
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
        // Store notification data to handle after splash screen completes
        // This ensures: Splash -> BottomNav -> BookingDetails flow
        await _storePendingNotification(initialMessage.data);
        if (kDebugMode) {
          print('FCM: Stored pending notification for post-splash navigation');
        }
      }

      // Listen for notification taps when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(handleMessageTap);
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error setting up notification tap handlers: $e');
      }
    }
  }

  /// Store pending notification data to handle after splash completes
  Future<void> _storePendingNotification(Map<String, dynamic> data) async {
    try {
      final jsonData = jsonEncode(data);
      await prefs.setString('pending_notification_data', jsonData);
      if (kDebugMode) {
        print('FCM: Stored pending notification data: $jsonData');
      }
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error storing pending notification: $e');
      }
    }
  }

  /// Check and handle pending notification (called after splash navigation)
  Future<void> handlePendingNotification() async {
    try {
      if (kDebugMode) {
        print('FCM: Checking for pending notification...');
      }
      
      final pendingData = prefs.getString('pending_notification_data');
      if (pendingData != null && pendingData.isNotEmpty) {
        if (kDebugMode) {
          print('FCM: Found pending notification data: $pendingData');
        }
        
        // Clear the pending notification
        await prefs.remove('pending_notification_data');
        
        // Parse and handle the notification
        final data = jsonDecode(pendingData) as Map<String, dynamic>;
        final type = data['type'] ?? data['notificationType'];
        final bookingId = data['booking_id'] ?? data['bookingId'];
        
        if (kDebugMode) {
          print('FCM: Handling pending notification - type: $type, bookingId: $bookingId');
        }
        
        // Handle wallet_cashback notification (no booking_id needed)
        if (type == "wallet_cashback") {
          if (kDebugMode) {
            print('FCM: Handling wallet_cashback pending notification');
          }
          // Wait for BottomNav to be fully ready, then navigate to wallet
          Future.delayed(const Duration(milliseconds: 500), () {
            try {
              final appRouter = GetIt.instance<AppRouter>();
              appRouter.push(const BmtWalletRoute());
              if (kDebugMode) {
                print('FCM: Navigated to BmtWalletRoute from pending notification');
              }
            } catch (routerError) {
              if (kDebugMode) {
                print('FCM: Error navigating to wallet: $routerError');
              }
            }
          });
        }
        // Handle membership notifications (no booking_id needed)
        else if (type == "membership_activated" || 
                 type == "membership_expiry_reminder" || 
                 type == "membership_expired") {
          if (kDebugMode) {
            print('FCM: Handling membership notification (type: $type)');
          }
          // Wait for BottomNav to be fully ready, then navigate to BMT Club
          Future.delayed(const Duration(milliseconds: 500), () {
            try {
              final appRouter = GetIt.instance<AppRouter>();
              appRouter.push(const BmtClubRoute());
              if (kDebugMode) {
                print('FCM: Navigated to BmtClubRoute from pending notification');
              }
            } catch (routerError) {
              if (kDebugMode) {
                print('FCM: Error navigating to BMT Club: $routerError');
              }
            }
          });
        }
        // Handle booking-related notifications (require booking_id)
        else if (bookingId != null && (
          type == "booking_created" || 
          type == "booking_updated" || 
          type == "customer_booking_created" ||
          type == "taskman_assigned" ||
          type == "booking_confirmed" ||
          type == "booking_rescheduled" ||
          type == "booking_cancelled" ||
          type == "booking_rejected" ||
          type == "taskman_enroute" ||
          type == "taskman_arrived" ||
          type == "task_started" ||
          type == "task_completed" ||
          type == "refund_processed" ||
          type == "feedback_prompt" ||
          type == "taskman_new_task" ||
          type == "taskman_start_with_otp"
        )) {
          try {
            final intId = int.parse(bookingId.toString());
            if (kDebugMode) {
              print('FCM: Parsed booking ID: $intId, navigating after delay...');
            }
            // Wait for BottomNav to be fully ready, then navigate
            // Use retry mechanism to ensure router is ready
            Future.delayed(const Duration(milliseconds: 500), () {
              _navigateToBookingDetailsWithRetry(intId);
            });
          } catch (e) {
            if (kDebugMode) {
              print('FCM: Invalid booking ID in pending notification: $e');
            }
          }
        } else {
          if (kDebugMode) {
            print('FCM: No valid booking ID or type in pending notification');
          }
        }
      } else {
        if (kDebugMode) {
          print('FCM: No pending notification found');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error handling pending notification: $e');
      }
    }
  }

  /// Handle notification tap navigation
  void handleMessageTap(RemoteMessage message) {
    try {
      final data = message.data;
      // Support both 'type' and 'notificationType' for backward compatibility
      final type = data['type'] ?? data['notificationType'];

      if (kDebugMode) {
        print('FCM: Handling notification tap - type: $type, data: $data');
      }

      switch (type) {
        case "booking_created":
        case "booking_updated":
        case "customer_booking_created":
        case "taskman_assigned":
        case "booking_confirmed":
        case "booking_rescheduled":
        case "booking_cancelled":
        case "booking_rejected":
        case "taskman_enroute":
        case "taskman_arrived":
        case "task_started":
        case "task_completed":
        case "refund_processed":
        case "feedback_prompt":
        case "taskman_new_task":
        case "taskman_start_with_otp":
          final bookingId = data['booking_id'] ?? data['bookingId'];
          if (bookingId != null) {
            try {
              final intId = int.parse(bookingId.toString());
              if (kDebugMode) {
                print('FCM: Navigating to BookingDetailsRoute with ID: $intId (type: $type)');
              }
              // Navigate directly to booking details
              _navigateToBookingDetails(intId);
            } catch (e) {
              if (kDebugMode) {
                print('FCM: Invalid booking ID format: $bookingId, error: $e');
              }
            }
          } else {
            if (kDebugMode) {
              print('FCM: booking_id is null in notification data');
            }
          }
          break;

        case "wallet_cashback":
          // Navigate to BMT Wallet page
          try {
            final appRouter = GetIt.instance<AppRouter>();
            appRouter.push(const BmtWalletRoute());
            if (kDebugMode) {
              print('FCM: Navigating to BmtWalletRoute (wallet_cashback)');
            }
          } catch (routerError) {
            if (kDebugMode) {
              print('FCM: Error accessing router: $routerError');
            }
          }
          break;

        case "membership_activated":
        case "membership_expiry_reminder":
        case "membership_expired":
          // Navigate to BMT Club page
          try {
            final appRouter = GetIt.instance<AppRouter>();
            appRouter.push(const BmtClubRoute());
            if (kDebugMode) {
              print('FCM: Navigating to BmtClubRoute (type: $type)');
            }
          } catch (routerError) {
            if (kDebugMode) {
              print('FCM: Error accessing router: $routerError');
            }
          }
          break;

        case "booking_completed":
          final bookingId = data['booking_id'] ?? data['bookingId'];
          if (bookingId != null) {
            try {
              final intId = int.parse(bookingId.toString());
              if (kDebugMode) {
                print('FCM: Navigating to RatingModelSheet with ID: $intId');
              }
              // For rating sheet, use Get.to as it's a modal/bottom sheet
              Get.to(() => RatingModelSheet(bookingId: intId));
            } catch (e) {
              if (kDebugMode) {
                print('FCM: Invalid booking ID format: $bookingId, error: $e');
              }
            }
          }
          break;

        default:
          if (kDebugMode) {
            print('FCM: Unhandled notification type: $type');
          }
      }
    } catch (e) {
      if (kDebugMode) {
        print('FCM: Error handling message tap: $e');
      }
      if (kDebugMode) {
        print('FCM: Error handling message tap: $e');
      }
    }
  }

  /// Navigate directly to booking details - simple and straightforward
  void _navigateToBookingDetails(int bookingId) {
    try {
      final appRouter = GetIt.instance<AppRouter>();
      appRouter.push(BookingDetailsRoute(bookingId: bookingId));
      
      if (kDebugMode) {
        print('FCM: Successfully navigated to BookingDetailsRoute with ID: $bookingId');
      }
    } catch (routerError) {
      if (kDebugMode) {
        print('FCM: Error accessing router: $routerError');
      }
    }
  }

  /// Navigate to booking details with retry mechanism (for terminated app state)
  void _navigateToBookingDetailsWithRetry(int bookingId, {int retryCount = 0}) {
    if (retryCount > 0) {
      if (kDebugMode) {
        print('FCM: Retry attempt $retryCount to navigate to booking details: $bookingId');
      }
    }
    
    try {
      final appRouter = GetIt.instance<AppRouter>();
      appRouter.push(BookingDetailsRoute(bookingId: bookingId));
      
      if (kDebugMode) {
        print('FCM: Successfully navigated to BookingDetailsRoute with ID: $bookingId');
      }
    } catch (routerError) {
      if (kDebugMode) {
        print('FCM: Error accessing router (attempt ${retryCount + 1}): $routerError');
      }
      
      // Retry up to 5 times with increasing delays if router not ready
      if (retryCount < 5) {
        Future.delayed(Duration(milliseconds: 500 * (retryCount + 1)), () {
          _navigateToBookingDetailsWithRetry(bookingId, retryCount: retryCount + 1);
        });
      } else {
        if (kDebugMode) {
          print('FCM: Failed to navigate after 5 retries');
        }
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
