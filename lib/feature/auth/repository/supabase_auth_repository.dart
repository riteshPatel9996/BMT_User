import 'package:bookmytask/core/services/device_info_service.dart';
import 'package:bookmytask/feature/auth/failures/auth_failure.dart';
import 'package:bookmytask/feature/auth/model/login_request.dart';
import 'package:bookmytask/feature/auth/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/exceptions/failure.dart';
import '../../../core/services/http/http_service.dart';

class SupabaseAuthRepoistory implements AuthRepository {
  final GoTrueClient supabaseAuth;
  final Ref ref;
  final HttpService httpService;
  SupabaseAuthRepoistory(this.ref,
      {required this.supabaseAuth, required this.httpService});

  @override
  Future<Either<AuthFailure, AuthResponse>> resendOtp(String phone) async {
    try {
      debugPrint("Resending OTP for phone: $phone");
      await supabaseAuth.resend(phone: phone, type: OtpType.sms);
      return Right(AuthResponse(user: null, session: null));
    } on AuthException catch (e) {
      debugPrint("AuthException in resendOtp: ${e.message}");
      return Left(AuthFailure(e.code.toString(), e.message));
    } catch (e) {
      debugPrint("Exception in resendOtp: $e");
      return Left(AuthFailure('resend_otp_error', e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthResponse>> signUpWithEmail(
      String email, String password) async {
    try {
      final user = await supabaseAuth.signUp(email: email, password: password);
      return Right(user);
    } catch (e) {
      return Left(AuthFailure('', e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthResponse>> signInWithEmail(
      {required String email, required String password}) async {
    try {
      final user = await supabaseAuth.signInWithPassword(
          email: email, password: password);
      return Right(user);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.code.toString(), e.message));
    }
  }

  @override
  Future<Either<AuthFailure, void>> signOut() async {
    try {
      await supabaseAuth.signOut();
      return Right('');
    } catch (e) {
      return Left(AuthFailure(e.toString(), e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, void>> sendResetEmail(String email) async {
    try {
      await supabaseAuth.resetPasswordForEmail(email,
          redirectTo: "com.flutternest.jammed://reset-callback");
      return Right('');
    } catch (e) {
      return Left(AuthFailure(e.toString(), e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, void>> updatePassword(String password) async {
    try {
      await supabaseAuth.updateUser(UserAttributes(password: password));
      return Right('');
    } catch (e) {
      return Left(AuthFailure(e.toString(), e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, void>> updateEmail(String email) async {
    try {
      await supabaseAuth.updateUser(UserAttributes(email: email));
      return Right('');
    } catch (e) {
      return Left(AuthFailure(e.toString(), e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> registerApiRequest(
      RegisterApiRequest registerRequest) async {
    try {
      final response = await httpService.post(
        url: '/register',
        data: registerRequest.toJson(),
      );

      return response.fold(
            (failure) {
          debugPrint('Register API Error: ${failure.message}');
          return Left(failure);
        },
            (success) {
          debugPrint('Register API Response Data: ${success.data}');
          if (success.data != null) {
            try {
              final String userId = success.data["user_id"];

              debugPrint("Registration successful for user: $userId");
              return Right(userId);
            } catch (parseError) {
              debugPrint("ERROR parsing register response: $parseError");
              return Left(
                  Failure('Failed to parse register response: $parseError', 500));
            }
          } else {
            debugPrint("ERROR: No data in register response");
            return const Left(Failure('No data in response', 500));
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in register: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  @override
  Future<Either<Failure, String>> loginApiRequest(
      LoginApiRequest loginRequest) async {
    try {
      final response = await httpService.post(
        url: '/login',
        data: loginRequest.toJson(),
      );

      return response.fold(
        (failure) {
          debugPrint('Login API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('Login API Response Data: ${success.data}');
          if (success.data != null) {
            try {
              final String userId = success.data["user_id"];

              debugPrint("Login successful for user: $userId");
              return Right(userId);
            } catch (parseError) {
              debugPrint("ERROR parsing login response: $parseError");
              return Left(
                  Failure('Failed to parse login response: $parseError', 500));
            }
          } else {
            debugPrint("ERROR: No data in login response");
            return const Left(Failure('No data in response', 500));
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in login: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  @override
  Future<Either<Failure, bool>> refreshTokenApi(
      LoginApiRequest refreshRequest) async {
    try {
      debugPrint("Refreshing push token...");

      final response = await httpService.post(
        url: '/refresh_push_token',
        data: refreshRequest.toJson(),
      );

      return response.fold(
        (failure) {
          debugPrint('Refresh Push Token API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('Refresh Push Token API Response Data: ${success.data}');
          debugPrint("Push token refreshed successfully");
          return const Right(true);
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in refreshPushToken: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> sendOtp(String phone,
      {bool resend = false}) async {
    try {
      debugPrint("Sending OTP to phone: $phone, resend: $resend");

      final requestBody = {
        'phone': phone,
        if (resend) 'resend': true,
      };

      final response = await httpService.post(
        url: '/auth_send_otp',
        data: requestBody,
      );

      return response.fold(
        (failure) {
          debugPrint('Send OTP API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('Send OTP API Response Data: ${success.data}');

          // Check if the response indicates success
          if (success.data != null && success.data['success'] == true) {
            return Right({'success': true});
          } else {
            // Handle error cases based on response data
            final error = success.data?['error'];
            if (error == 'otp_already_sent') {
              final retryInSeconds = success.data?['retry_in_seconds'] ?? 45;
              return Left(Failure('Retry in ${retryInSeconds} seconds', 409));
            } else if (error == 'resend_rate_limited') {
              final retryInSeconds = success.data?['retry_in_seconds'] ?? 45;
              return Left(Failure('Retry in ${retryInSeconds} seconds', 429));
            } else if (error == 'sms_failed') {
              return Left(Failure('sms_failed', 502));
            } else {
              return Left(Failure('Unknown error occurred', 500));
            }
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in sendOtp: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> verifyOtp(
      String phone, String otp) async {
    try {
      debugPrint("Verifying OTP for phone: $phone");

      final requestBody = {
        'phone': phone,
        'otp': otp,
      };

      final response = await httpService.post(
        url: '/auth_verify_otp',
        data: requestBody,
      );

      return response.fold(
        (failure) {
          debugPrint('Verify OTP API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('Verify OTP API Response Data: ${success.data}');

          // Check if the response indicates success
          if (success.data != null && success.data['success'] == true) {
            return Right({'success': true});
          } else {
            // Handle error cases based on response data
            final error = success.data?['error'];
            if (error == 'otp_not_found') {
              return Left(Failure('otp_not_found', 400));
            } else if (error == 'invalid_otp') {
              return Left(Failure('invalid_otp', 400));
            } else if (error == 'otp_expired') {
              return Left(Failure('otp_expired', 400));
            } else if (error == 'too_many_attempts') {
              return Left(Failure('too_many_attempts', 429));
            } else {
              return Left(Failure('Invalid request', 400));
            }
          }
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in verifyOtp: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }

  @override
  Future<Either<AuthFailure, AuthResponse>> signUpWithPhone(
      String phone) async {
    try {
      debugPrint("Signing up with phone: $phone");

      await supabaseAuth.signInWithOtp(phone: phone);
      return Right(AuthResponse(
        user: null,
        session: null,
      ));
    } on AuthException catch (e) {
      debugPrint("AuthException in signUpWithPhone: ${e.message}");
      return Left(AuthFailure(e.code.toString(), e.message));
    } catch (e) {
      debugPrint("Exception in signUpWithPhone: $e");
      return Left(AuthFailure('signup_phone_error', e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthResponse>> signInWithPhone(
      String phone) async {
    try {
      debugPrint("Signing in with phone: $phone");
      await supabaseAuth.signInWithOtp(phone: phone);
      return Right(AuthResponse(
        user: null,
        session: null,
      ));
    } on AuthException catch (e) {
      debugPrint("AuthException in signInWithPhone: ${e.message}");
      return Left(AuthFailure(e.code.toString(), e.message));
    } catch (e) {
      debugPrint("Exception in signInWithPhone: $e");
      return Left(AuthFailure('signin_phone_error', e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthResponse>> verifyPhoneOtp({
    required String phone,
    required String token,
    required OtpType type,
  }) async {
    try {
      debugPrint("Verifying phone OTP for phone: $phone, type: $type");
      // supabaseAuth.signInWithPassword(password: password)
      final response = await supabaseAuth.verifyOTP(
        phone: phone,
        token: token,
        type: type,
      );
      return Right(response);
    } on AuthException catch (e) {
      debugPrint("AuthException in verifyPhoneOtp: ${e.message}");
      return Left(AuthFailure(e.code.toString(), e.message));
    } catch (e) {
      debugPrint("Exception in verifyPhoneOtp: $e");
      return Left(AuthFailure('verify_phone_otp_error', e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> logoutApi() async {
    try {
      debugPrint("Calling logout API...");

      // Get installation ID from device info service
      final installationId =
          await DeviceInfoService.instance.getInstallationId();

      final requestBody = {
        'installation_id': installationId,
      };

      final response = await httpService.post(
        url: '/logout',
        data: requestBody,
      );

      return response.fold(
        (failure) {
          debugPrint('Logout API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('Logout API Response Data: ${success.data}');
          debugPrint("Logout API call successful");
          return const Right(true);
        },
      );
    } catch (e) {
      debugPrint("EXCEPTION in logoutApi: $e");
      return Left(Failure('Exception occurred: $e', 500));
    }
  }
}
