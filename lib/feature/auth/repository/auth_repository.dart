import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/feature/auth/failures/auth_failure.dart';
import 'package:bookmytask/feature/auth/repository/supabase_auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepoistory(supabaseAuth: ref.watch(supabaseAuthProvider));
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
}
