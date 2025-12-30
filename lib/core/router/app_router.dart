import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/entry/screens/task_list_screen.dart';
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
        AutoRoute(page: EmailLoginRoute.page),
        AutoRoute(page: OtpVerificationRoute.page),
        AutoRoute(page: SignUpRoute.page),
        AutoRoute(page: UsernameSelectionRoute.page),
        AutoRoute(page: LocationSelectionRoute.page),
        AutoRoute(page: LocationBottomSheetRoute.page),
        AutoRoute(page: HomeRoute.page),
        AutoRoute(page: InteriorRoute.page),
        AutoRoute(page: TaskCategoriesRoute.page),
        AutoRoute(
          page: TaskCategoriesWebRoute.page,
          path: '/service-web-route/:categoryId'
        ),
        AutoRoute(page: ServicesRoute.page),
        AutoRoute(page: RequestServiceRoute.page),
        AutoRoute(page: ProfileRoute.page),
        AutoRoute(page: EditProfileRoute.page),
        AutoRoute(page: BmtClubRoute.page),
        AutoRoute(page: YourBookingPlaneRoute.page),
        AutoRoute(page: BookingDetailsRoute.page),
        AutoRoute(page: PlanDetailsWebRoute.page),
        AutoRoute(page: AboutRoute.page),
        AutoRoute(page: HelloBMTRoute.page),
        AutoRoute(page: BMTGoalsRoute.page),
        AutoRoute(page: InvestorRelationsRoute.page),
        AutoRoute(page: BottomNavBarRoute.page),
        AutoRoute(page: HelpAndSupportRoute.page),
        AutoRoute(page: AddressRoute.page),
        AutoRoute(page: ReferAndEarnRoute.page),
        AutoRoute(page: BmtWalletRoute.page),
        AutoRoute(page: MediaViewerRoute.page),
        AutoRoute(page: TaskListRoute.page),
        AutoRoute(page: EmptyCartRoute.page),
        AutoRoute(page: CartScreenRoute.page),
        AutoRoute(page: PrivacyPolicyRoute.page),
        AutoRoute(page: TermsAndConditionsRoute.page),
        AutoRoute(page: TermsServiceRoute.page),
      ];
}
