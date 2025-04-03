// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i11;
import 'package:bookmytask/feature/auth/screens/location_selection_page.dart'
    as _i3;
import 'package:bookmytask/feature/auth/screens/login_page.dart' as _i4;
import 'package:bookmytask/feature/auth/screens/otp_verification_page.dart'
    as _i5;
import 'package:bookmytask/feature/auth/screens/signup_page.dart' as _i6;
import 'package:bookmytask/feature/auth/screens/username_selection_page.dart'
    as _i10;
import 'package:bookmytask/feature/auth/widgets/location_bottom_sheet.dart'
    as _i2;
import 'package:bookmytask/feature/entry/screens/splash_screen.dart' as _i7;
import 'package:bookmytask/feature/home/screens/home_page.dart' as _i1;
import 'package:bookmytask/feature/task/screens/task_category_screen.dart'
    as _i8;
import 'package:bookmytask/feature/tasks/screens/task_list_screen.dart' as _i9;
import 'package:bookmytask/feature/user/model/user_model.dart' as _i13;
import 'package:flutter/material.dart' as _i12;

abstract class $AppRouter extends _i11.RootStackRouter {
  $AppRouter({super.navigatorKey});

  @override
  final Map<String, _i11.PageFactory> pagesMap = {
    HomeRoute.name: (routeData) {
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i1.HomePage(),
      );
    },
    LocationBottomSheetRoute.name: (routeData) {
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i2.LocationBottomSheetPage(),
      );
    },
    LocationSelectionRoute.name: (routeData) {
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i3.LocationSelectionPage(),
      );
    },
    LoginRoute.name: (routeData) {
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i4.LoginPage(),
      );
    },
    OtpVerificationRoute.name: (routeData) {
      final args = routeData.argsAs<OtpVerificationRouteArgs>();
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i5.OtpVerificationPage(
          key: args.key,
          phoneNumber: args.phoneNumber,
        ),
      );
    },
    SignUpRoute.name: (routeData) {
      final args = routeData.argsAs<SignUpRouteArgs>();
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i6.SignUpPage(
          key: args.key,
          phoneNumber: args.phoneNumber,
          
        ),
      );
    },
    SplashScreen.name: (routeData) {
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i7.SplashScreen(),
      );
    },
    TaskCategoriesRoute.name: (routeData) {
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i8.TaskCategoriesPage(),
      );
    },
    TaskListScreen.name: (routeData) {
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i9.TaskListScreen(),
      );
    },
    UsernameSelectionRoute.name: (routeData) {
      final args = routeData.argsAs<UsernameSelectionRouteArgs>();
      return _i11.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i10.UsernameSelectionPage(
          key: args.key,
          user: args.user,
        ),
      );
    },
  };
}

/// generated route for
/// [_i1.HomePage]
class HomeRoute extends _i11.PageRouteInfo<void> {
  const HomeRoute({List<_i11.PageRouteInfo>? children})
      : super(
          HomeRoute.name,
          initialChildren: children,
        );

  static const String name = 'HomeRoute';

  static const _i11.PageInfo<void> page = _i11.PageInfo<void>(name);
}

/// generated route for
/// [_i2.LocationBottomSheetPage]
class LocationBottomSheetRoute extends _i11.PageRouteInfo<void> {
  const LocationBottomSheetRoute({List<_i11.PageRouteInfo>? children})
      : super(
          LocationBottomSheetRoute.name,
          initialChildren: children,
        );

  static const String name = 'LocationBottomSheetRoute';

  static const _i11.PageInfo<void> page = _i11.PageInfo<void>(name);
}

/// generated route for
/// [_i3.LocationSelectionPage]
class LocationSelectionRoute extends _i11.PageRouteInfo<void> {
  const LocationSelectionRoute({List<_i11.PageRouteInfo>? children})
      : super(
          LocationSelectionRoute.name,
          initialChildren: children,
        );

  static const String name = 'LocationSelectionRoute';

  static const _i11.PageInfo<void> page = _i11.PageInfo<void>(name);
}

/// generated route for
/// [_i4.LoginPage]
class LoginRoute extends _i11.PageRouteInfo<void> {
  const LoginRoute({List<_i11.PageRouteInfo>? children})
      : super(
          LoginRoute.name,
          initialChildren: children,
        );

  static const String name = 'LoginRoute';

  static const _i11.PageInfo<void> page = _i11.PageInfo<void>(name);
}

/// generated route for
/// [_i5.OtpVerificationPage]
class OtpVerificationRoute
    extends _i11.PageRouteInfo<OtpVerificationRouteArgs> {
  OtpVerificationRoute({
    _i12.Key? key,
    required String phoneNumber,
    List<_i11.PageRouteInfo>? children,
  }) : super(
          OtpVerificationRoute.name,
          args: OtpVerificationRouteArgs(
            key: key,
            phoneNumber: phoneNumber,
          ),
          initialChildren: children,
        );

  static const String name = 'OtpVerificationRoute';

  static const _i11.PageInfo<OtpVerificationRouteArgs> page =
      _i11.PageInfo<OtpVerificationRouteArgs>(name);
}

class OtpVerificationRouteArgs {
  const OtpVerificationRouteArgs({
    this.key,
    required this.phoneNumber,
  });

  final _i12.Key? key;

  final String phoneNumber;

  @override
  String toString() {
    return 'OtpVerificationRouteArgs{key: $key, phoneNumber: $phoneNumber}';
  }
}

/// generated route for
/// [_i6.SignUpPage]
class SignUpRoute extends _i11.PageRouteInfo<SignUpRouteArgs> {
  SignUpRoute({
    _i12.Key? key,
    required String phoneNumber,
    List<_i11.PageRouteInfo>? children,
  }) : super(
          SignUpRoute.name,
          args: SignUpRouteArgs(
            key: key,
            phoneNumber: phoneNumber,
          ),
          initialChildren: children,
        );

  static const String name = 'SignUpRoute';

  static const _i11.PageInfo<SignUpRouteArgs> page =
      _i11.PageInfo<SignUpRouteArgs>(name);
}

class SignUpRouteArgs {
  const SignUpRouteArgs({
    this.key,
    required this.phoneNumber,
  });

  final _i12.Key? key;

  final String phoneNumber;

  @override
  String toString() {
    return 'SignUpRouteArgs{key: $key, phoneNumber: $phoneNumber}';
  }
}

/// generated route for
/// [_i7.SplashScreen]
class SplashScreen extends _i11.PageRouteInfo<void> {
  const SplashScreen({List<_i11.PageRouteInfo>? children})
      : super(
          SplashScreen.name,
          initialChildren: children,
        );

  static const String name = 'SplashScreen';

  static const _i11.PageInfo<void> page = _i11.PageInfo<void>(name);
}

/// generated route for
/// [_i8.TaskCategoriesPage]
class TaskCategoriesRoute extends _i11.PageRouteInfo<void> {
  const TaskCategoriesRoute({List<_i11.PageRouteInfo>? children})
      : super(
          TaskCategoriesRoute.name,
          initialChildren: children,
        );

  static const String name = 'TaskCategoriesRoute';

  static const _i11.PageInfo<void> page = _i11.PageInfo<void>(name);
}

/// generated route for
/// [_i9.TaskListScreen]
class TaskListScreen extends _i11.PageRouteInfo<void> {
  const TaskListScreen({List<_i11.PageRouteInfo>? children})
      : super(
          TaskListScreen.name,
          initialChildren: children,
        );

  static const String name = 'TaskListScreen';

  static const _i11.PageInfo<void> page = _i11.PageInfo<void>(name);
}

/// generated route for
/// [_i10.UsernameSelectionPage]
class UsernameSelectionRoute
    extends _i11.PageRouteInfo<UsernameSelectionRouteArgs> {
  UsernameSelectionRoute({
    _i12.Key? key,
    required _i13.UserModel user,
    List<_i11.PageRouteInfo>? children,
  }) : super(
          UsernameSelectionRoute.name,
          args: UsernameSelectionRouteArgs(
            key: key,
            user: user,
          ),
          initialChildren: children,
        );

  static const String name = 'UsernameSelectionRoute';

  static const _i11.PageInfo<UsernameSelectionRouteArgs> page =
      _i11.PageInfo<UsernameSelectionRouteArgs>(name);
}

class UsernameSelectionRouteArgs {
  const UsernameSelectionRouteArgs({
    this.key,
    required this.user,
  });

  final _i12.Key? key;

  final _i13.UserModel user;

  @override
  String toString() {
    return 'UsernameSelectionRouteArgs{key: $key, user: $user}';
  }
}
