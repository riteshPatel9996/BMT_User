import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/guest_login_provider.dart';
import 'package:bookmytask/core/provider/supbase_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/auth/widgets/login_web_modal.dart';
import 'package:bookmytask/feature/task/widgets/cart_icon_with_count.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/router/app_router.gr.dart';

class HomeAppBar extends ConsumerStatefulWidget {
  const HomeAppBar({
    super.key,
    this.isProfileSearch = false,
  });
  final bool? isProfileSearch;

  @override
  ConsumerState<HomeAppBar> createState() => _HomeAppBarState();
}

class _HomeAppBarState extends ConsumerState<HomeAppBar> {
  String selectedCity = 'Mumbai';

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isMobile? 20: isTablet? 40: 121),
      child: isTablet ? _buildMobileLayout(isMobile) : _buildWebLayout(),
    );
  }

  Widget _buildMobileLayout(bool isMobile) {
    return Column(
      children: [
        InkWell(
          splashColor: Colors.transparent,
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          onTap: () {
            final currentRoute = context.router.current.name;
            if (currentRoute != HomeRoute.name) {
              context.router.replaceAll([const HomeRoute()]);
            }
          },
          child: SvgPicture.asset(
            SvgPaths.bookMyTask,
            height: 40,
          ),
        ),
        SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: _buildNavigationItems(isMobile)),
      ],
    );
  }

  Widget _buildWebLayout() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: InkWell(
            splashColor: Colors.transparent,
            focusColor: Colors.transparent,
            hoverColor: Colors.transparent,
            onTap: () {
              final currentRoute = context.router.current.name;
              if (currentRoute != HomeRoute.name) {
                context.router.replaceAll([const HomeRoute()]);
              }
            },
            child: SvgPicture.asset(
              SvgPaths.bookMyTask,
              height: 39,
            ),
          ),
        ),
        // Use FittedBox to scale navigation items if needed
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              ..._getNavigationItems(isMobile: false),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildNavigationItems(bool isMobile) {
    if (isMobile) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: _getNavigationItems(isMobile: true),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: _getNavigationItems(isMobile: true),
    );
  }

  List<Widget> _getNavigationItems({required bool isMobile}) {
    return [
      _buildCityDropdown(isMobile),
      isMobile ? horizontalSpaceRegular : horizontalSpaceMedium,
      _buildAllServicesButton(isMobile),
      isMobile ? horizontalSpaceRegular : horizontalSpaceMedium,
      const CartIconWithCount(),
      isMobile ? horizontalSpaceRegular : horizontalSpaceMedium,
      _buildIconButton(
        Icon(
          Icons.person_outline,
          color: AppColors.greyColor2,
          size: isMobile ? 26 : 30,
        ),
        () {
          _handleProfileIconTap();
        },
      ),
    ];
  }

  Widget _buildCityDropdown(bool isMobile) {
    return DropdownMenuTheme(
      data: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: MaterialStateProperty.all(Colors.white),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCity,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            size: 32,
            color: Colors.black54,
          ),
          style: appTextTheme.titleMedium?.copyWith(
            color: const Color(0xff6A6A6A),
            fontWeight: FontWeight.w400,
            fontSize: isMobile ? 20 : 24,
          ),
          items: ['Mumbai', 'Thane', 'Pune'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: appTextTheme.displayMedium?.copyWith(
                  color: AppColors.greyColor2,
                  fontSize: isMobile ? 20 : 24,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) => setState(() => selectedCity = value!),
        ),
      ),
    );
  }

  Widget _buildAllServicesButton(bool isMobile) {
    return InkWell(
      splashColor: Colors.transparent,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      onTap: () {
        // showDialog(
        //     context: context, builder: (context) => const UsernameWebModal());
        // showDialog(
        // context: context, builder: (context) => const LoginWebModal());
        // showDialog(
        //     context: context,
        //     builder: (context) => OtpVerificationWebModal(phoneNumber: ''));
      },
      child: Text(
        'All Services',
        style: appTextTheme.displayMedium?.copyWith(
          color: AppColors.greyColor2,
          fontSize: isMobile ? 20 : 24,
        ),
      ),
    );
  }

  Widget _buildIconButton(Widget widget, VoidCallback onPressed) {
    return InkWell(
        splashColor: Colors.transparent,
        focusColor: Colors.transparent,
        hoverColor: Colors.transparent,
        onTap: onPressed,
        child: widget);
  }

  void _handleProfileIconTap() {
    final isLoggedIn = ref.read(isLoggedInProvider);
    if (isLoggedIn) {
      final currentRoute = context.router.current.name;
      if (currentRoute != ProfileRoute.name) {
        context.router.replaceAll([ProfileRoute()]);
      }
    } else {
      showDialog(
        context: context,
        builder: (context) => const LoginWebModal(),
      );
    }
  }
}
