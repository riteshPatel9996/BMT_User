import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/auth/widgets/login_web_modal.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthGuard {
  static bool requireAuth(BuildContext context, WidgetRef ref) {
    final session = ref.read(supabaseAuthProvider).currentSession;

    if (session == null) {
      if (kIsWeb) {
        showDialog(
          context: context,
          builder: (context) => const LoginWebModal(),
        );
      } else {
        context.router.push(const LoginRoute());
      }
      return false;
    }

    return true;
  }
}