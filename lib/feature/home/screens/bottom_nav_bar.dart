import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/feature/home/screens/home_page.dart';
import 'package:bookmytask/feature/home/screens/services_page.dart';
import 'package:bookmytask/feature/home/widgets/scrolling_services.dart';
import 'package:bookmytask/feature/profile/screens/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

@RoutePage()
class BottomNavBarPage extends StatefulWidget {
  BottomNavBarPage({super.key, this.currentIndex = 0});
  int currentIndex;

  @override
  State<BottomNavBarPage> createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBarPage> {

  List<Widget> screens = [
    HomePage(),
    ServicesPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[widget.currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              spreadRadius: 0,
              offset: Offset(0, -1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: Container(
            height: 60,
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: _buildNavItem(
                    icon: SvgPaths.homeIcon,
                    index: 0,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 30),
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: _buildNavItem(
                    icon: SvgPaths.appLogo,
                    index: 1,
                    alignment: Alignment.center,
                  ),
                ),
                Expanded(
                  flex: 1,
                  child: _buildNavItem(
                    icon: SvgPaths.profileIcon,
                    index: 2,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 30),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildNavItem({
    required String icon,
    required int index,
    Alignment alignment = Alignment.center,
    EdgeInsets padding = EdgeInsets.zero,
  }) {
    final bool isSelected = widget.currentIndex == index;
    return Container(
      alignment: alignment,
      padding: padding,
      child: IconButton(
        onPressed: () => setState(() => widget.currentIndex = index),
        icon: SvgPicture.asset(
          icon,
          color: isSelected ? AppColors.primary : AppColors.greyColor2,
        ),
      ),
    );
  }
}