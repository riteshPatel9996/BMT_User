import 'dart:async';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

@RoutePage()
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 3), () {
      final supabaseAuth = ref.read(supabaseAuthProvider);
      if (supabaseAuth.currentSession != null) {
        context.router.replaceAll(kIsWeb ? [HomeRoute()] : [BottomNavBarRoute()]);
      } else {
         context.router.replaceAll([const LoginRoute()]);
        // context.router.replaceAll([const EmailLoginRoute()]);
      }
    });
  }

  // @override
  // void initState() {
  //   super.initState();
  //   Timer(
  //       const Duration(seconds: 3),
  //       () =>
  //           ref.read(sharedPrefsProvider).getBool(PrefKeys.isLoggedIn) == false
  //               ? context.router.replace(const TaskListScreen())
  //               : context.router.replace(const HomeRoute()));
  // }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Image(image: AssetImage(AppPaths.logo))),
    );
  }
}
