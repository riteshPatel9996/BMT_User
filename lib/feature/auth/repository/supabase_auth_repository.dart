import 'package:bookmytask/feature/auth/failures/auth_failure.dart';
import 'package:bookmytask/feature/auth/repository/auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthRepoistory implements AuthRepository {
  SupabaseAuthRepoistory({required this.supabaseAuth});
  final GoTrueClient supabaseAuth;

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
      final user = await supabaseAuth.signOut();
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
}
