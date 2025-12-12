import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGuard {
  static bool requireAuth(BuildContext context, WidgetRef ref) {
    final session = ref.read(supabaseAuthProvider).currentSession;

    if (session == null) {
      context.router.push( const LoginRoute());
      return false;
    }

    return true;
  }
}

final _authStateStreamProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

final isLoggedInProvider = Provider<bool>((ref) {
  final authStateAsync = ref.watch(_authStateStreamProvider);
  return authStateAsync.when(
    data: (authState) => authState.session != null,
    loading: () {
      final session = Supabase.instance.client.auth.currentSession;
      return session != null;
    },
    error: (_, __) {
      final session = Supabase.instance.client.auth.currentSession;
      return session != null;
    },
  );
});