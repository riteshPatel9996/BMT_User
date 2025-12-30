import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/guest_login_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/widgets/cart_icon_with_count.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'address_dropdown_widget.dart';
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
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    
    final horizontalPadding = isMobile
        ? 16.0
        : isTablet
            ? 32.0
            : 121.0;
    
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: _buildWebLayout()
    );
  }

  Widget _buildWebLayout() {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    return isDesktop ?Row(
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
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              _getNavigationItems(),
            ],
          ),
        )
      ],
    ) : Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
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
            height: 39,
          ),
        ),
        verticalSpaceSmall,
        FittedBox(
          fit: BoxFit.scaleDown,
          child: _getNavigationItems(),
        )
      ],
    );
  }

  Widget _getNavigationItems() {
    return Row(
      children: [
        _buildCityDropdown(),
        horizontalSpaceMedium,
        // _buildAllServicesButton(isMobile),
        // isMobile ? horizontalSpaceRegular : horizontalSpaceMedium,
        const CartIconWithCount(),
        horizontalSpaceMedium,
        _buildIconButton(
          const Icon(
            Icons.person_outline,
            color: AppColors.greyColor2,
            size: 30,
          ),
          () {
            _handleProfileIconTap();
          },
        )
      ],
    );
  }

  Widget _buildCityDropdown() {
    return const AddressDropdownWidget();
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
    if (AuthGuard.requireAuth(context, ref)) {
      final currentRoute = context.router.current.name;
      if (currentRoute != ProfileRoute.name) {
        context.router.replaceAll([ProfileRoute()]);
      }
    }
  }
}
