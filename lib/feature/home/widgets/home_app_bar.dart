import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/router/app_router.gr.dart';

class HomeAppBar extends ConsumerStatefulWidget {
  const HomeAppBar({super.key, this.isProfileSearch = false});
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
      padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.of(context).size.width * .1),
      child: isTablet ? _buildMobileLayout(isMobile) : _buildWebLayout(),
    );
  }

  Widget _buildMobileLayout(bool isMobile) {
    return Column(
      children: [
        SvgPicture.asset(
          SvgPaths.bookMyTask,
          height: 40,
        ),
        _buildNavigationItems(isMobile),
      ],
    );
  }

  Widget _buildWebLayout() {
    return Row(
      children: [
        SvgPicture.asset(
          SvgPaths.bookMyTask,
          height: 40,
        ),
        const Spacer(),
        ..._getNavigationItems(),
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

  List<Widget> _getNavigationItems({bool isMobile = false}) {
    return [
      _buildCityDropdown(isMobile),
      horizontalSpaceRegular,
      _buildAllServicesButton(isMobile),
      horizontalSpaceRegular,
      _buildIconButton(
        SvgPicture.asset(
          width: isMobile ? 22 : 26,
          height: isMobile ? 16 : 20,
          SvgPaths.checklist,
        ),
        () {},
      ),
      horizontalSpaceRegular,
      _buildIconButton(
        Icon(
          Icons.person_outline,
          color: AppColors.greyColor2,
          size: isMobile ? 26 : 30,
        ),
        () => context.router.push(const ProfileRoute()),
      ),
    ];
  }

  Widget _buildCityDropdown(bool isMobile) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: selectedCity,
        icon: const Icon(
          Icons.keyboard_arrow_down,
          size: 32,
          color: Colors.black54,
        ),
        style: appTextTheme.titleMedium?.copyWith(
          color: Colors.grey.shade600,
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
    );
  }

  Widget _buildAllServicesButton(bool isMobile) {
    return InkWell(
      onTap: () {},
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
    return InkWell(onTap: onPressed, child: widget);
  }
}
