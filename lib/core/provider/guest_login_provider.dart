import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';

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

final isLoggedInProvider = Provider<bool>((ref) {
  final session = ref.watch(supabaseAuthProvider).currentSession;
  return session != null;
});