import 'dart:io';
import 'dart:ui';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/prefs_keys.dart';

class DeviceInfoService {
  static final DeviceInfoService _instance = DeviceInfoService._internal();
  factory DeviceInfoService() => _instance;
  DeviceInfoService._internal();

  static String get _installationIdKey => PrefKeys.installationId;

  static DeviceInfoService get instance => _instance;

  late DeviceInfoPlugin _deviceInfo;
  late PackageInfo _packageInfo;
  String? _installationId;
  String? _fcmToken;

  Future<void> initialize() async {
    _deviceInfo = DeviceInfoPlugin();
    _packageInfo = await PackageInfo.fromPlatform();
  }

  /// Get or generate installation ID (UUID)
  Future<String> getInstallationId() async {
    if (_installationId != null) return _installationId!;
    
    // Try to get from shared preferences first
    final prefs = await SharedPreferences.getInstance();
    final savedInstallationId = prefs.getString(_installationIdKey);
    
    if (savedInstallationId != null && savedInstallationId.isNotEmpty) {
      // Use saved installation ID
      _installationId = savedInstallationId;
      return _installationId!;
    }
    
    // Generate a new UUID for this installation
    _installationId = const Uuid().v4();
    
    // Save to shared preferences
    await prefs.setString(_installationIdKey, _installationId!);
    
    return _installationId!;
  }

  /// Set FCM token
  void setFcmToken(String token) {
    _fcmToken = token;
  }

  /// Get FCM token
  String? getFcmToken() {
    return _fcmToken;
  }

  /// Get installation ID synchronously if already loaded
  String? getInstallationIdSync() {
    return _installationId;
  }

  /// Clear installation ID (useful for testing or reset)
  Future<void> clearInstallationId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_installationIdKey);
    _installationId = null;
  }

  /// Check if installation ID exists in shared preferences
  Future<bool> hasInstallationId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_installationIdKey);
  }

  /// Get installation ID directly from shared preferences
  Future<String?> getInstallationIdFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_installationIdKey);
  }

  /// Get platform (android/ios)
  String getPlatform() {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'unknown';
  }

  /// Get app ID
  String getAppId() {
    return 'bmt';
  }

  /// Get app version
  String getAppVersion() {
    return _packageInfo.version;
  }

  /// Get OS version
  Future<String> getOsVersion() async {
    if (kIsWeb) return 'web';
    
    if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      return androidInfo.version.release;
    } else if (Platform.isIOS) {
      final iosInfo = await _deviceInfo.iosInfo;
      return iosInfo.systemVersion;
    }
    
    return 'unknown';
  }

  /// Get device model
  Future<String> getDeviceModel() async {
    if (kIsWeb) return 'web';
    
    if (Platform.isAndroid) {
      final androidInfo = await _deviceInfo.androidInfo;
      return '${androidInfo.brand} ${androidInfo.model}';
    } else if (Platform.isIOS) {
      final iosInfo = await _deviceInfo.iosInfo;
      return iosInfo.model;
    }
    
    return 'unknown';
  }

  /// Get locale
  String getLocale() {
    if (kIsWeb) {
      // Use PlatformDispatcher for web compatibility
      final locale = PlatformDispatcher.instance.locale;
      if (locale.countryCode != null && locale.countryCode!.isNotEmpty) {
        return '${locale.languageCode}_${locale.countryCode}';
      }
      return locale.languageCode;
    } else {
      // Use Platform.localeName for mobile platforms
      return Platform.localeName;
    }
  }

  /// Get all device info for login request
  /// On iOS, waits for FCM token if not available yet (with timeout)
  Future<Map<String, String>> getDeviceInfoForLogin(String userId) async {
    String fcmToken = getFcmToken() ?? '';
    
    // On iOS, if FCM token is not available, wait for it (with timeout)
    if (fcmToken.isEmpty && !kIsWeb && Platform.isIOS) {
      fcmToken = await _waitForFcmTokenWithTimeout();
    }
    
    return {
      'installation_id': await getInstallationId(),
      'platform': getPlatform(),
      'fcm_token': fcmToken,
      'app_id': getAppId(),
      'app_version': getAppVersion(),
      'os_version': await getOsVersion(),
      'device_model': await getDeviceModel(),
      'locale': getLocale(),
      'user_id': userId,
      'user_type': 'user',
    };
  }
  
  /// Wait for FCM token to become available (with timeout)
  /// Returns empty string if timeout is reached
  Future<String> _waitForFcmTokenWithTimeout({int maxWaitSeconds = 3}) async {
    final startTime = DateTime.now();
    
    while (DateTime.now().difference(startTime).inSeconds < maxWaitSeconds) {
      final token = getFcmToken();
      if (token != null && token.isNotEmpty) {
        if (kDebugMode) {
          print('DeviceInfoService: FCM token obtained after waiting');
        }
        return token;
      }
      // Wait 300ms before checking again
      await Future.delayed(const Duration(milliseconds: 300));
    }
    
    // Timeout reached, return empty string
    if (kDebugMode) {
      print('DeviceInfoService: FCM token not available after ${maxWaitSeconds}s timeout');
    }
    return '';
  }
}


