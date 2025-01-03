// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i13;
import 'package:bookmytask/feature/auth/screens/location_selection_page.dart'
    as _i4;
import 'package:bookmytask/feature/auth/screens/login_page.dart' as _i5;
import 'package:bookmytask/feature/auth/screens/otp_verification_page.dart'
    as _i6;
import 'package:bookmytask/feature/auth/screens/signup_page.dart' as _i8;
import 'package:bookmytask/feature/auth/screens/username_selection_page.dart'
    as _i12;
import 'package:bookmytask/feature/auth/widgets/location_bottom_sheet.dart'
    as _i3;
import 'package:bookmytask/feature/entry/screens/splash_screen.dart' as _i9;
import 'package:bookmytask/feature/home/screens/home_page.dart' as _i2;
import 'package:bookmytask/feature/profile/screens/edit_profile.dart' as _i1;
import 'package:bookmytask/feature/profile/screens/profile_page.dart' as _i7;
import 'package:bookmytask/feature/task/screens/task_category_screen.dart'
    as _i10;
import 'package:bookmytask/feature/tasks/screens/task_list_screen.dart' as _i11;
import 'package:flutter/material.dart' as _i14;

abstract class $AppRouter extends _i13.RootStackRouter {
  $AppRouter({super.navigatorKey});

  @override
  final Map<String, _i13.PageFactory> pagesMap = {
    EditProfileRoute.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i1.EditProfilePage(),
      );
    },
    HomeRoute.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i2.HomePage(),
      );
    },
    LocationBottomSheetRoute.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i3.LocationBottomSheetPage(),
      );
    },
    LocationSelectionRoute.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i4.LocationSelectionPage(),
      );
    },
    LoginRoute.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i5.LoginPage(),
      );
    },
    OtpVerificationRoute.name: (routeData) {
      final args = routeData.argsAs<OtpVerificationRouteArgs>();
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i6.OtpVerificationPage(
          key: args.key,
          phoneNumber: args.phoneNumber,
        ),
      );
    },
    ProfileRoute.name: (routeData) {
      final args = routeData.argsAs<ProfileRouteArgs>(
          orElse: () => const ProfileRouteArgs());
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i7.ProfilePage(key: args.key),
      );
    },
    SignUpRoute.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i8.SignUpPage(),
      );
    },
    SplashScreen.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i9.SplashScreen(),
      );
    },
    TaskCategoriesRoute.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i10.TaskCategoriesPage(),
      );
    },
    TaskListScreen.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i11.TaskListScreen(),
      );
    },
    UsernameSelectionRoute.name: (routeData) {
      return _i13.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i12.UsernameSelectionPage(),
      );
    },
  };
}

/// generated route for
/// [_i1.EditProfilePage]
class EditProfileRoute extends _i13.PageRouteInfo<void> {
  const EditProfileRoute({List<_i13.PageRouteInfo>? children})
      : super(
          EditProfileRoute.name,
          initialChildren: children,
        );

  static const String name = 'EditProfileRoute';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}

/// generated route for
/// [_i2.HomePage]
class HomeRoute extends _i13.PageRouteInfo<void> {
  const HomeRoute({List<_i13.PageRouteInfo>? children})
      : super(
          HomeRoute.name,
          initialChildren: children,
        );

  static const String name = 'HomeRoute';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}

/// generated route for
/// [_i3.LocationBottomSheetPage]
class LocationBottomSheetRoute extends _i13.PageRouteInfo<void> {
  const LocationBottomSheetRoute({List<_i13.PageRouteInfo>? children})
      : super(
          LocationBottomSheetRoute.name,
          initialChildren: children,
        );

  static const String name = 'LocationBottomSheetRoute';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}

/// generated route for
/// [_i4.LocationSelectionPage]
class LocationSelectionRoute extends _i13.PageRouteInfo<void> {
  const LocationSelectionRoute({List<_i13.PageRouteInfo>? children})
      : super(
          LocationSelectionRoute.name,
          initialChildren: children,
        );

  static const String name = 'LocationSelectionRoute';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}

/// generated route for
/// [_i5.LoginPage]
class LoginRoute extends _i13.PageRouteInfo<void> {
  const LoginRoute({List<_i13.PageRouteInfo>? children})
      : super(
          LoginRoute.name,
          initialChildren: children,
        );

  static const String name = 'LoginRoute';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}

/// generated route for
/// [_i6.OtpVerificationPage]
class OtpVerificationRoute
    extends _i13.PageRouteInfo<OtpVerificationRouteArgs> {
  OtpVerificationRoute({
    _i14.Key? key,
    required String phoneNumber,
    List<_i13.PageRouteInfo>? children,
  }) : super(
          OtpVerificationRoute.name,
          args: OtpVerificationRouteArgs(
            key: key,
            phoneNumber: phoneNumber,
          ),
          initialChildren: children,
        );

  static const String name = 'OtpVerificationRoute';

  static const _i13.PageInfo<OtpVerificationRouteArgs> page =
      _i13.PageInfo<OtpVerificationRouteArgs>(name);
}

class OtpVerificationRouteArgs {
  const OtpVerificationRouteArgs({
    this.key,
    required this.phoneNumber,
  });

  final _i14.Key? key;

  final String phoneNumber;

  @override
  String toString() {
    return 'OtpVerificationRouteArgs{key: $key, phoneNumber: $phoneNumber}';
  }
}

/// generated route for
/// [_i7.ProfilePage]
class ProfileRoute extends _i13.PageRouteInfo<ProfileRouteArgs> {
  ProfileRoute({
    _i14.Key? key,
    List<_i13.PageRouteInfo>? children,
  }) : super(
          ProfileRoute.name,
          args: ProfileRouteArgs(key: key),
          initialChildren: children,
        );

  static const String name = 'ProfileRoute';

  static const _i13.PageInfo<ProfileRouteArgs> page =
      _i13.PageInfo<ProfileRouteArgs>(name);
}

class ProfileRouteArgs {
  const ProfileRouteArgs({this.key});

  final _i14.Key? key;

  @override
  String toString() {
    return 'ProfileRouteArgs{key: $key}';
  }
}

/// generated route for
/// [_i8.SignUpPage]
class SignUpRoute extends _i13.PageRouteInfo<void> {
  const SignUpRoute({List<_i13.PageRouteInfo>? children})
      : super(
          SignUpRoute.name,
          initialChildren: children,
        );

  static const String name = 'SignUpRoute';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}

/// generated route for
/// [_i9.SplashScreen]
class SplashScreen extends _i13.PageRouteInfo<void> {
  const SplashScreen({List<_i13.PageRouteInfo>? children})
      : super(
          SplashScreen.name,
          initialChildren: children,
        );

  static const String name = 'SplashScreen';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}

/// generated route for
/// [_i10.TaskCategoriesPage]
class TaskCategoriesRoute extends _i13.PageRouteInfo<void> {
  const TaskCategoriesRoute({List<_i13.PageRouteInfo>? children})
      : super(
          TaskCategoriesRoute.name,
          initialChildren: children,
        );

  static const String name = 'TaskCategoriesRoute';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}

/// generated route for
/// [_i11.TaskListScreen]
class TaskListScreen extends _i13.PageRouteInfo<void> {
  const TaskListScreen({List<_i13.PageRouteInfo>? children})
      : super(
          TaskListScreen.name,
          initialChildren: children,
        );

  static const String name = 'TaskListScreen';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}

/// generated route for
/// [_i12.UsernameSelectionPage]
class UsernameSelectionRoute extends _i13.PageRouteInfo<void> {
  const UsernameSelectionRoute({List<_i13.PageRouteInfo>? children})
      : super(
          UsernameSelectionRoute.name,
          initialChildren: children,
        );

  static const String name = 'UsernameSelectionRoute';

  static const _i13.PageInfo<void> page = _i13.PageInfo<void>(name);
}
