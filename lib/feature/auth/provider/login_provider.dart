import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/device_info_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/feature/auth/model/login_request.dart';
import 'package:bookmytask/feature/auth/repository/auth_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref);
});

class AuthService {
  final Ref ref;
  AuthService(this.ref);

  Future<void> logout() async {
    final logoutResult = await ref.read(authRepositoryProvider).logoutApi();
    logoutResult.fold(
      (failure) {
        if (kDebugMode) {
          print('Logout API failed: ${failure.message}');
        }
      },
      (success) {
        if (kDebugMode) {
          print('Logout API successful');
        }
      },
    );
  }

  Future<void> login(String userId, {bool isSignUp = false}) async {
    await ref.read(prefsProvider).setString(PrefKeys.userId, userId);
    // Call loginApiRequest for notification setup
    try {
      final deviceInfoService = ref.read(deviceInfoServiceProvider);
      final deviceInfo = await deviceInfoService.getDeviceInfoForLogin(userId);
      // Create LoginApiRequest and call the API
      final loginRequest = LoginApiRequest(
        installationId: deviceInfo['installation_id']!,
        platform: deviceInfo['platform']!,
        fcmToken: deviceInfo['fcm_token']!,
        appId: deviceInfo['app_id']!,
        appVersion: deviceInfo['app_version']!,
        osVersion: deviceInfo['os_version']!,
        deviceModel: deviceInfo['device_model']!,
        locale: deviceInfo['locale']!,
        userId: deviceInfo['user_id']!,
        userType: deviceInfo['user_type']!,
      );
      // Call the login API request
      final loginApiResult =
          await ref.read(authRepositoryProvider).loginApiRequest(loginRequest);
      loginApiResult.fold(
        (failure) {
          if (kDebugMode) {
            print('Login API request failed: ${failure.message}');
          }
        },
        (userId) {
          if (kDebugMode) {
            print('Login API request successful for user: $userId');
          }
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error calling login API request: $e');
      }
    }

    // // Debug: Print session info
    // if (kDebugMode) {
    //   final session = authResponse.session;
    //   if (session != null) {
    //     print(
    //         'Login successful - Session expires at: ${DateTime.fromMillisecondsSinceEpoch((session.expiresAt ?? 0) * 1000)}');
    //     print('Current time: ${DateTime.now()}');
    //   }
    // }

    // Set loading to false only after all operations complete
  }
}
