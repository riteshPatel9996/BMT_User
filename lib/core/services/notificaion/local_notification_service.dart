import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:get_it/get_it.dart';
import '../../../feature/profile/screens/web_profile_card/dialogs/rating_model_sheet.dart';
import '../../../core/router/app_router.dart';
import '../../../core/router/app_router.gr.dart';

final localNoitifcationServiceProvider =
    Provider<LocalNotificationService>((ref) {
  return LocalNotificationService();
});


class LocalNotificationService {
  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    // Android initialization
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings("@mipmap/ic_launcher");

    // iOS initialization
    // Note: onDidReceiveLocalNotification was removed in flutter_local_notifications 18.0.0+
      // All notification handling is now done through onDidReceiveNotificationResponse
    // Request permissions automatically during initialization
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // This handles notification taps for both Android and iOS
        handleLocalMessageTap(details);
      },
    );

    // Create Android notification channel (required for Android 8.0+)
    if (Platform.isAndroid) {
      await _createNotificationChannel();
    }
  }

  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'pushNotification', // id
      'pushNotificationChannel', // name
      description: 'Channel for app notifications',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> createNotification(RemoteMessage remoteMessage) async {
    final data = jsonEncode(remoteMessage.data);

    try {
      final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      final NotificationDetails notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          "pushNotification",
          "pushNotificationChannel",
          channelDescription: "Channel for app notifications",
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
          enableVibration: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      await notificationsPlugin.show(
        id,
        remoteMessage.notification?.title ?? 'Notification',
        remoteMessage.notification?.body ?? '',
        notificationDetails,
        payload: data,
      );
    } catch (e) {
      print("Notification error: $e");
    }
  }

  void handleLocalMessageTap(NotificationResponse response) {
    if (response.payload == null) return;

    try {
      final Map<String, dynamic> data = jsonDecode(response.payload!);
      // Support both 'type' and 'notificationType' for backward compatibility
      final String? type = data['type'] ?? data['notificationType'];

      print('LocalNotification: Handling tap - type: $type, data: $data');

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
              print('LocalNotification: Navigating to BookingDetailsRoute with ID: $intId (type: $type)');
              // Navigate directly to booking details
              _navigateToBookingDetails(intId);
            } catch (e) {
              print('LocalNotification: Invalid booking ID format: $bookingId, error: $e');
            }
          } else {
            print('LocalNotification: booking_id is null in notification data');
          }
          break;

        case "wallet_cashback":
          // Navigate to BMT Wallet page
          try {
            final appRouter = GetIt.instance<AppRouter>();
            appRouter.push(const BmtWalletRoute());
            print('LocalNotification: Navigating to BmtWalletRoute (wallet_cashback)');
          } catch (routerError) {
            print('LocalNotification: Error accessing router: $routerError');
          }
          break;

        case "membership_activated":
        case "membership_expiry_reminder":
        case "membership_expired":
          // Navigate to BMT Club page
          try {
            final appRouter = GetIt.instance<AppRouter>();
            appRouter.push(const BmtClubRoute());
            print('LocalNotification: Navigating to BmtClubRoute (type: $type)');
          } catch (routerError) {
            print('LocalNotification: Error accessing router: $routerError');
          }
          break;

        case "booking_completed":
          final bookingId = data['booking_id'] ?? data['bookingId'];
          if (bookingId != null) {
            try {
              final intId = int.parse(bookingId.toString());
              print('LocalNotification: Navigating to RatingModelSheet with ID: $intId');
              // For rating sheet, use Get.to as it's a modal/bottom sheet
              Get.to(() => RatingModelSheet(bookingId: intId));
            } catch (e) {
              print('LocalNotification: Invalid booking ID format: $bookingId, error: $e');
            }
          }
          break;

        default:
          print('LocalNotification: Unhandled notification type: $type');
      }
    } catch (e) {
      print('LocalNotification: Error handling tap: $e');
    }
  }

  /// Navigate directly to booking details - simple and straightforward
  void _navigateToBookingDetails(int bookingId) {
    try {
      final appRouter = GetIt.instance<AppRouter>();
      appRouter.push(BookingDetailsRoute(bookingId: bookingId));
      print('LocalNotification: Navigating to BookingDetailsRoute with ID: $bookingId');
    } catch (routerError) {
      print('LocalNotification: Error accessing router: $routerError');
    }
  }
}
