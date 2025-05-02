import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final routerProvider = Provider<AppRouter>((ref) {
  return AppRouter();
});

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends $AppRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: SplashScreen.page, initial: true),
    AutoRoute(
      page: LoginRoute.page,
    ),
    AutoRoute(page: OtpVerificationRoute.page),
    AutoRoute(page: SignUpRoute.page),
    AutoRoute(page: UsernameSelectionRoute.page),
    AutoRoute(page: LocationSelectionRoute.page),
    AutoRoute(page: LocationBottomSheetRoute.page),
    AutoRoute(page: TaskListScreen.page),
    AutoRoute(page: HomeRoute.page),
    AutoRoute(page: ProfileRoute.page),
    AutoRoute(page: TaskCategoriesRoute.page),
    AutoRoute(page: EmailLoginRoute.page),
    AutoRoute(page: AboutRoute.page),
  ];
}
