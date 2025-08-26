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
  SupabaseAuthRepoistory(this.ref,{required this.supabaseAuth,required this.httpService});

  @override
  Future<Either<AuthFailure, AuthResponse>> signUpWithEmail(String email, String password) async {
    try {
      final user = await supabaseAuth.signUp(email: email, password: password);
      return Right(user);
    } catch (e) {
      return Left(AuthFailure('', e.toString()));
    }
  }

  @override
  Future<Either<AuthFailure, AuthResponse>> signInWithEmail({
      required String email, required String password}) async {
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
      await supabaseAuth.resetPasswordForEmail(email,redirectTo: "com.flutternest.jammed://reset-callback");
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
  Future<Either<Failure, String>> loginApiRequest(LoginApiRequest loginRequest) async {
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
              return Left(Failure('Failed to parse login response: $parseError', 500));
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
  Future<Either<Failure, bool>> refreshTokenApi(LoginApiRequest refreshRequest) async {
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

}
