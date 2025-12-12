import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/feature/auth/failures/auth_failure.dart';
import 'package:bookmytask/feature/auth/model/login_request.dart';
import 'package:bookmytask/feature/auth/repository/supabase_auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/exceptions/failure.dart';
import '../../../core/services/http/http_service_provider.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepoistory(ref,
      supabaseAuth: ref.watch(supabaseAuthProvider),
      httpService: ref.watch(httpServiceProvider));
});

abstract class AuthRepository {
  Future<Either<AuthFailure, AuthResponse>> signUpWithEmail(
      String email, String password);
  Future<Either<AuthFailure, AuthResponse>> signInWithEmail(
      {required String email, required String password});
  Future<Either<AuthFailure, void>> signOut();
  Future<Either<AuthFailure, void>> sendResetEmail(String email);
  Future<Either<AuthFailure, void>> updatePassword(String password);
  Future<Either<AuthFailure, void>> updateEmail(String email);
  Future<Either<Failure, String>> registerApiRequest(
      RegisterApiRequest registerRequest);
  Future<Either<Failure, String>> loginApiRequest(LoginApiRequest loginRequest);
  Future<Either<Failure, bool>> refreshTokenApi(LoginApiRequest refreshRequest);
  Future<Either<Failure, Map<String, dynamic>>> sendOtp(String phone,
      {bool resend = false});
  Future<Either<Failure, Map<String, dynamic>>> verifyOtp(
      String phone, String otp);

  // Phone authentication methods
  Future<Either<AuthFailure, AuthResponse>> signUpWithPhone(String phone);
  Future<Either<AuthFailure, AuthResponse>> signInWithPhone(String phone);
  Future<Either<AuthFailure, AuthResponse>> verifyPhoneOtp({
    required String phone,
    required String token,
    required OtpType type,
  });
  Future<Either<AuthFailure, AuthResponse>> resendOtp(String phone);
  Future<Either<Failure, bool>> logoutApi();
}
