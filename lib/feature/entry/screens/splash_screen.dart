import 'dart:async';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/core/provider/fcm_notification_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

@RoutePage()
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xff61007D),
              Color(0xffB000E3),
            ],
          ),
        ),
        child:kIsWeb ?
        Stack(
          children: [
            Center(
              child: Lottie.asset(
                'assets/animations/splash.json',
                fit: BoxFit.contain,
                repeat: false,
                onLoaded: (composition) {
                  Future.delayed(composition.duration, () {
                    _navigate();
                  });
                },
              ),
            ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Image.asset(
                height: MediaQuery.of(context).size.height * .4,
                AppPaths.splashLogoIcon,
              ),
            ),
          ],
        ) : Column(
          children: [
            SizedBox(height: MediaQuery.of(context).size.height * .3),
            Center(
              child: Lottie.asset(
                'assets/animations/splash.json',
                fit: BoxFit.contain,
                repeat: false,
                onLoaded: (composition) {
                  Future.delayed(composition.duration, () {
                    _navigate();
                  });
                },
              ),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.bottomLeft,
              child: Image.asset(
                height: MediaQuery.of(context).size.height * .55,
                AppPaths.splashLogoIcon,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _navigate() {
    final supabaseAuth = ref.read(supabaseAuthProvider);
    if (supabaseAuth.currentSession != null) {
      context.router.replaceAll(
         kIsWeb ? [const HomeRoute()] : [BottomNavBarRoute()],
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 1200), () {
          if (kDebugMode) {
            print('Splash: Calling handlePendingNotification after navigation');
          }
          ref.read(fcmNotificationServiceProvider).handlePendingNotification();
        });
      });
    } else {
      context.router.replace(
        kIsWeb ? const HomeRoute() : const TaskListRoute(),
      );
    }
  }
}
