import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/device_info_provider.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/services/appsflyer_service.dart';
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
    
    try {
      final deviceInfoService = ref.read(deviceInfoServiceProvider);
      final deviceInfo = await deviceInfoService.getDeviceInfoForLogin(userId);
      
      if (isSignUp) {
        final referralCode = AppsFlyerService.getReferralCode();
        final registerRequest = RegisterApiRequest(
          installationId: deviceInfo['installation_id']!,
          platform: deviceInfo['platform']!,
          fcmToken: deviceInfo['fcm_token']!,
          appId: deviceInfo['app_id']!,
          appVersion: deviceInfo['app_version']!,
          osVersion: deviceInfo['os_version']!,
          deviceModel: deviceInfo['device_model']!,
          locale: deviceInfo['locale']!,
          userId: deviceInfo['user_id']!,
          referralCode: referralCode,
        );
        
        final registerApiResult =
            await ref.read(authRepositoryProvider).registerApiRequest(registerRequest);
        registerApiResult.fold(
          (failure) {
            if (kDebugMode) {
              print('Register API request failed: ${failure.message}');
            }
          },
          (userId) {
            if (kDebugMode) {
              print('Register API request successful for user: $userId');
            }
          },
        );
      } else {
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
            
            // If FCM token was empty, set up a listener to send it when available
            if (deviceInfo['fcm_token']?.isEmpty ?? true) {
              if (kDebugMode) {
                print('Login: FCM token was empty, will send when token becomes available');
              }
              // The token refresh listener will automatically send device info when token is available
            }
          },
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error calling ${isSignUp ? 'register' : 'login'} API request: $e');
      }
    }
  }
}
