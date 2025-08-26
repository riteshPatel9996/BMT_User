import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/notificaion/notification_service.dart';
import 'shared_prefs_provider.dart';

final fcmNotificationServiceProvider = Provider<FcmNotificationsService>((ref) {
  final fcm = FirebaseMessaging.instance;
  final prefs = ref.watch(prefsProvider);
  return FcmNotificationsService(fcm: fcm, prefs: prefs, ref: ref);
});
