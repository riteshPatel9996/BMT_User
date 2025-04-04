// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:auto_route/auto_route.dart' as _i16;
import 'package:bookmytask/feature/auth/screens/location_selection_page.dart'
    as _i7;
import 'package:bookmytask/feature/auth/screens/login_page.dart' as _i8;
import 'package:bookmytask/feature/auth/screens/otp_verification_page.dart'
    as _i9;
import 'package:bookmytask/feature/auth/screens/signup_page.dart' as _i11;
import 'package:bookmytask/feature/auth/screens/username_selection_page.dart'
    as _i15;
import 'package:bookmytask/feature/auth/widgets/location_bottom_sheet.dart'
    as _i6;
import 'package:bookmytask/feature/entry/screens/splash_screen.dart' as _i12;
import 'package:bookmytask/feature/home/screens/home_page.dart' as _i5;
import 'package:bookmytask/feature/profile/screens/profile_page.dart' as _i10;
import 'package:bookmytask/feature/profile/screens/sub_screens/about/about_page.dart'
    as _i1;
import 'package:bookmytask/feature/profile/screens/sub_screens/about/sub_screens/bmt_goals_page.dart'
    as _i2;
import 'package:bookmytask/feature/profile/screens/sub_screens/about/sub_screens/hello_bmt_page.dart'
    as _i4;
import 'package:bookmytask/feature/profile/screens/sub_screens/edit_profile.dart'
    as _i3;
import 'package:bookmytask/feature/task/screens/task_category_screen.dart'
    as _i13;
import 'package:bookmytask/feature/tasks/screens/task_list_screen.dart' as _i14;
import 'package:bookmytask/feature/user/model/user_model.dart' as _i18;
import 'package:flutter/material.dart' as _i17;

abstract class $AppRouter extends _i16.RootStackRouter {
  $AppRouter({super.navigatorKey});

  @override
  final Map<String, _i16.PageFactory> pagesMap = {
    AboutRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i1.AboutPage(),
      );
    },
    BMTGoalsRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i2.BMTGoalsPage(),
      );
    },
    EditProfileRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i3.EditProfilePage(),
      );
    },
    HelloBMTRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i4.HelloBMTPage(),
      );
    },
    HomeRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i5.HomePage(),
      );
    },
    LocationBottomSheetRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i6.LocationBottomSheetPage(),
      );
    },
    LocationSelectionRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i7.LocationSelectionPage(),
      );
    },
    LoginRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i8.LoginPage(),
      );
    },
    OtpVerificationRoute.name: (routeData) {
      final args = routeData.argsAs<OtpVerificationRouteArgs>();
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i9.OtpVerificationPage(
          key: args.key,
          phoneNumber: args.phoneNumber,
        ),
      );
    },
    ProfileRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i10.ProfilePage(),
      );
    },
    SignUpRoute.name: (routeData) {
      final args = routeData.argsAs<SignUpRouteArgs>();
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i11.SignUpPage(
          key: args.key,
          phoneNumber: args.phoneNumber,
        ),
      );
    },
    SplashScreen.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i12.SplashScreen(),
      );
    },
    TaskCategoriesRoute.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i13.TaskCategoriesPage(),
      );
    },
    TaskListScreen.name: (routeData) {
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const _i14.TaskListScreen(),
      );
    },
    UsernameSelectionRoute.name: (routeData) {
      final args = routeData.argsAs<UsernameSelectionRouteArgs>();
      return _i16.AutoRoutePage<dynamic>(
        routeData: routeData,
        child: _i15.UsernameSelectionPage(
          key: args.key,
          user: args.user,
        ),
      );
    },
  };
}

/// generated route for
/// [_i1.AboutPage]
class AboutRoute extends _i16.PageRouteInfo<void> {
  const AboutRoute({List<_i16.PageRouteInfo>? children})
      : super(
          AboutRoute.name,
          initialChildren: children,
        );

  static const String name = 'AboutRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i2.BMTGoalsPage]
class BMTGoalsRoute extends _i16.PageRouteInfo<void> {
  const BMTGoalsRoute({List<_i16.PageRouteInfo>? children})
      : super(
          BMTGoalsRoute.name,
          initialChildren: children,
        );

  static const String name = 'BMTGoalsRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i3.EditProfilePage]
class EditProfileRoute extends _i16.PageRouteInfo<void> {
  const EditProfileRoute({List<_i16.PageRouteInfo>? children})
      : super(
          EditProfileRoute.name,
          initialChildren: children,
        );

  static const String name = 'EditProfileRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i4.HelloBMTPage]
class HelloBMTRoute extends _i16.PageRouteInfo<void> {
  const HelloBMTRoute({List<_i16.PageRouteInfo>? children})
      : super(
          HelloBMTRoute.name,
          initialChildren: children,
        );

  static const String name = 'HelloBMTRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i5.HomePage]
class HomeRoute extends _i16.PageRouteInfo<void> {
  const HomeRoute({List<_i16.PageRouteInfo>? children})
      : super(
          HomeRoute.name,
          initialChildren: children,
        );

  static const String name = 'HomeRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i6.LocationBottomSheetPage]
class LocationBottomSheetRoute extends _i16.PageRouteInfo<void> {
  const LocationBottomSheetRoute({List<_i16.PageRouteInfo>? children})
      : super(
          LocationBottomSheetRoute.name,
          initialChildren: children,
        );

  static const String name = 'LocationBottomSheetRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i7.LocationSelectionPage]
class LocationSelectionRoute extends _i16.PageRouteInfo<void> {
  const LocationSelectionRoute({List<_i16.PageRouteInfo>? children})
      : super(
          LocationSelectionRoute.name,
          initialChildren: children,
        );

  static const String name = 'LocationSelectionRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i8.LoginPage]
class LoginRoute extends _i16.PageRouteInfo<void> {
  const LoginRoute({List<_i16.PageRouteInfo>? children})
      : super(
          LoginRoute.name,
          initialChildren: children,
        );

  static const String name = 'LoginRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i9.OtpVerificationPage]
class OtpVerificationRoute
    extends _i16.PageRouteInfo<OtpVerificationRouteArgs> {
  OtpVerificationRoute({
    _i17.Key? key,
    required String phoneNumber,
    List<_i16.PageRouteInfo>? children,
  }) : super(
          OtpVerificationRoute.name,
          args: OtpVerificationRouteArgs(
            key: key,
            phoneNumber: phoneNumber,
          ),
          initialChildren: children,
        );

  static const String name = 'OtpVerificationRoute';

  static const _i16.PageInfo<OtpVerificationRouteArgs> page =
      _i16.PageInfo<OtpVerificationRouteArgs>(name);
}

class OtpVerificationRouteArgs {
  const OtpVerificationRouteArgs({
    this.key,
    required this.phoneNumber,
  });

  final _i17.Key? key;

  final String phoneNumber;

  @override
  String toString() {
    return 'OtpVerificationRouteArgs{key: $key, phoneNumber: $phoneNumber}';
  }
}

/// generated route for
/// [_i10.ProfilePage]
class ProfileRoute extends _i16.PageRouteInfo<void> {
  const ProfileRoute({List<_i16.PageRouteInfo>? children})
      : super(
          ProfileRoute.name,
          initialChildren: children,
        );

  static const String name = 'ProfileRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i11.SignUpPage]
class SignUpRoute extends _i16.PageRouteInfo<SignUpRouteArgs> {
  SignUpRoute({
    _i17.Key? key,
    required String phoneNumber,
    List<_i16.PageRouteInfo>? children,
  }) : super(
          SignUpRoute.name,
          args: SignUpRouteArgs(
            key: key,
            phoneNumber: phoneNumber,
          ),
          initialChildren: children,
        );

  static const String name = 'SignUpRoute';

  static const _i16.PageInfo<SignUpRouteArgs> page =
      _i16.PageInfo<SignUpRouteArgs>(name);
}

class SignUpRouteArgs {
  const SignUpRouteArgs({
    this.key,
    required this.phoneNumber,
  });

  final _i17.Key? key;

  final String phoneNumber;

  @override
  String toString() {
    return 'SignUpRouteArgs{key: $key, phoneNumber: $phoneNumber}';
  }
}

/// generated route for
/// [_i12.SplashScreen]
class SplashScreen extends _i16.PageRouteInfo<void> {
  const SplashScreen({List<_i16.PageRouteInfo>? children})
      : super(
          SplashScreen.name,
          initialChildren: children,
        );

  static const String name = 'SplashScreen';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i13.TaskCategoriesPage]
class TaskCategoriesRoute extends _i16.PageRouteInfo<void> {
  const TaskCategoriesRoute({List<_i16.PageRouteInfo>? children})
      : super(
          TaskCategoriesRoute.name,
          initialChildren: children,
        );

  static const String name = 'TaskCategoriesRoute';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i14.TaskListScreen]
class TaskListScreen extends _i16.PageRouteInfo<void> {
  const TaskListScreen({List<_i16.PageRouteInfo>? children})
      : super(
          TaskListScreen.name,
          initialChildren: children,
        );

  static const String name = 'TaskListScreen';

  static const _i16.PageInfo<void> page = _i16.PageInfo<void>(name);
}

/// generated route for
/// [_i15.UsernameSelectionPage]
class UsernameSelectionRoute
    extends _i16.PageRouteInfo<UsernameSelectionRouteArgs> {
  UsernameSelectionRoute({
    _i17.Key? key,
    required _i18.UserModel user,
    List<_i16.PageRouteInfo>? children,
  }) : super(
          UsernameSelectionRoute.name,
          args: UsernameSelectionRouteArgs(
            key: key,
            user: user,
          ),
          initialChildren: children,
        );

  static const String name = 'UsernameSelectionRoute';

  static const _i16.PageInfo<UsernameSelectionRouteArgs> page =
      _i16.PageInfo<UsernameSelectionRouteArgs>(name);
}

class UsernameSelectionRouteArgs {
  const UsernameSelectionRouteArgs({
    this.key,
    required this.user,
  });

  final _i17.Key? key;

  final _i18.UserModel user;

  @override
  String toString() {
    return 'UsernameSelectionRouteArgs{key: $key, user: $user}';
  }
}
