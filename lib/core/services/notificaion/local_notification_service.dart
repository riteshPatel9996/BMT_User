import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import '../../../feature/profile/screens/sub_screens/your_booking_and_plan/booking_details.dart';
import '../../../feature/profile/screens/web_profile_card/dialogs/rating_model_sheet.dart';

final localNoitifcationServiceProvider =
    Provider<LocalNotificationService>((ref) {
  return LocalNotificationService();
});


class LocalNotificationService {
  final FlutterLocalNotificationsPlugin notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  void initialize() {
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: AndroidInitializationSettings("@mipmap/ic_launcher"),
    );

    notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        handleLocalMessageTap(details);
      },
    );
  }

  Future<void> createNotification(RemoteMessage remoteMessage) async {
    final data = jsonEncode(remoteMessage.data);

    try {
      final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      const NotificationDetails notificationDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          "pushNotification",
          "pushNotificationChannel",
          channelDescription: "Channel for app notifications",
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      );

      await notificationsPlugin.show(
        id,
        remoteMessage.notification?.title,
        remoteMessage.notification?.body,
        notificationDetails,
        payload: data,
      );
    } catch (e) {
      print("Notification error: $e");
    }
  }

  void handleLocalMessageTap(NotificationResponse response) {
    if (response.payload == null) return;

    final Map<String, dynamic> data = jsonDecode(response.payload!);
    final String? type = data['notificationType'];

    switch (type) {
      case "booking_created":
      case "booking_updated":
        final bookingId = data['booking_id'];
        if (bookingId != null) {
          Get.to(() => BookingDetailsPage(bookingId: bookingId));
        }
        break;

      // case "package_booking_created":
      //   final packageBookingId = data['package_booking_id'];
      //   if (packageBookingId != null) {
      //     Get.to(() =>
      //         PackageBookingDetailsScreen(packageBookingId: packageBookingId));
      //   }
      //   break;

      case "booking_completed":
        final bookingId = data['booking_id'];
        if (bookingId != null) {
          Get.to(() => RatingModelSheet(bookingId: bookingId));
        }
        break;

      default:
        // fallback (optional)
        Get.snackbar("Notification", "Unhandled notification type: $type");
    }
  }
}
