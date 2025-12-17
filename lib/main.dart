import 'package:bookmytask/core/config/config.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.dart';
import 'package:bookmytask/core/theme/app_theme.dart';
import 'package:bookmytask/core/services/appsflyer_service.dart';
import 'package:bookmytask/core/services/device_info_service.dart';
import 'package:bookmytask/core/provider/fcm_notification_provider.dart';
import 'package:bookmytask/core/services/notificaion/local_notification_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'firebase_options.dart';

final getIt = GetIt.instance;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Cap the global image cache to reduce memory pressure on raster thread
  try {
    PaintingBinding.instance.imageCache.maximumSize = 100; // number of images
    PaintingBinding.instance.imageCache.maximumSizeBytes = 50 << 20; // ~50MB
  } catch (_) {
    // Ignore if binding not ready on some platforms; safe to continue
  }

  // Initialize Firebase FIRST (before other services that might need it)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: Config.databaseUrl,
    anonKey: Config.anonKey,
  );

  await AppsFlyerService.initialize();
  await DeviceInfoService.instance.initialize();

  getIt.registerSingleton<AppRouter>(AppRouter());
  SharedPreferences prefs =  await SharedPreferences.getInstance();
  
  runApp(ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: const MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});
  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) {
        // Initialize local notifications for foreground notifications
        await ref.read(localNoitifcationServiceProvider).initialize();
        // Initialize FCM notifications
        ref.read(fcmNotificationServiceProvider).initialize();
      }
    });
    
    AppsFlyerService.setReferralCallback((String referralCode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('🎉 Referral Received!'),
              content: Text('Referral Code: $referralCode'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      });
    });
  }

  final appRouter = getIt<AppRouter>();
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      minTextAdapt: true,
      splitScreenMode: true,
      designSize: const Size(390, 844),
      builder: (context, child) {
        return MaterialApp.router(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.0),
                  boldText: false,
                  ),
              child: ResponsiveBreakpoints.builder(
                child: child!,
                breakpoints: [
                  const Breakpoint(start: 0, end: 600, name: MOBILE),
                  const Breakpoint(start: 601, end: 1100, name: TABLET),
                  const Breakpoint(start: 1100, end: 1920, name: DESKTOP),
                  const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
                ],
              ),
            );
          },
          routerConfig: appRouter.config(),
          title: 'Book My Task',
          theme: AppTheme.lightTheme,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
