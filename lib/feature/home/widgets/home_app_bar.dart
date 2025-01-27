import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/home/widgets/search_bar_home_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../../core/router/app_router.gr.dart';

class HomeAppBar extends ConsumerStatefulWidget {
   HomeAppBar({super.key,this.isProfileSearch =false});
  bool? isProfileSearch;

  @override
  ConsumerState<HomeAppBar> createState() => _HomeAppBarState();
}

class _HomeAppBarState extends ConsumerState<HomeAppBar> {
  String selectedCity = 'Mumbai';

  @override
  Widget build(BuildContext context) {
    final isMobileDevice = ref.watch(checkDeviceProvider);
    // Get screen width
    final screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 600;

    return isMobileDevice
        ? Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Row(
              children: [
                Row(
                  children: [
                    Text(
                      'Home',
                      style: appTextTheme.titleSmall?.copyWith(
                        color: AppColors.greyColor2,
                      ),
                    ),
                    horizontalSpaceSmall,
                    SvgPicture.asset(
                      SvgPaths.arrowDownIcon,
                      height: 8,
                      width: 8,
                      color: AppColors.greyColor2,
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    SvgPicture.asset(
                      SvgPaths.checklist,
                      height: 20,
                      width: 20,
                      color: AppColors.greyColor2,
                    ),
                    horizontalSpaceRegular,
                    InkWell(
                      onTap: (){
                        context.router.push( ProfileRoute());
                      },
                      child: Icon(
                        Icons.person_outline,
                        color: AppColors.greyColor2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        : AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            title: Padding(
              padding: EdgeInsets.symmetric(
                // Adjust horizontal padding based on screen size
                horizontal: screenWidth * (isMobile ? 0.02 : 0.1),
                vertical: 16.0,
              ),
              child: Row(
                children: [
                  // Logo
                  SvgPicture.asset(
                    SvgPaths.bookMyTask,
                    // Make logo smaller on mobile
                    height: isMobile ? 30 : null,
                  ),
                  const Spacer(),
                  if (!isMobile) ...[
                    // Desktop view items
                    _buildCityDropdown(),
                    _buildAllServicesButton(),
                    _buildIconButton(
                      SvgPaths.checklist,
                      () {},
                    ),
                    _buildProfileButton(),
                  ] else ...[
                    // Mobile view items
                    _buildCityDropdown(),
                    _buildIconButton(
                      SvgPaths.checklist,
                      () {},
                    ),
                    _buildProfileButton(),
                  ],
                ],
              ),
            ),
            // Add bottom bar for mobile view
            bottom: isMobile
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(40),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: _buildAllServicesButton(),
                    ),
                  )
                : null,
          );
  }

  Widget _buildCityDropdown() {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        iconEnabledColor: Colors.white,
        value: selectedCity,
        icon: const Icon(
          Icons.keyboard_arrow_down,
          size: 32,
          color: Colors.black54,
        ),
        style: appTextTheme.titleMedium?.copyWith(
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w400,
        ),
        items: ['Mumbai', 'Thane', 'Pune'].map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value,
              style: appTextTheme.titleMedium?.copyWith(
                fontSize: MediaQuery.of(context).size.width < 600 ? 16 : 19,
                fontWeight: FontWeight.w400,
                color: AppColors.greyColor2,
              ),
            ),
          );
        }).toList(),
        onChanged: (value) {
          setState(() {
            selectedCity = value!;
          });
        },
      ),
    );
  }

  Widget _buildAllServicesButton() {
    return TextButton(
      onPressed: () {},
      child: Text(
        'All Services',
        style: appTextTheme.titleMedium?.copyWith(
          fontSize: MediaQuery.of(context).size.width < 600 ? 16 : 19,
          fontWeight: FontWeight.w400,
          color: AppColors.greyColor2,
        ),
      ),
    );
  }

  Widget _buildIconButton(String svgPath, VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: SvgPicture.asset(
        svgPath,
        height: 20,
        width: 20,
        color: AppColors.greyColor2,
      ),
    );
  }

  Widget _buildProfileButton() {
    return IconButton(
      icon: Icon(
        Icons.person_outline,
        color: AppColors.greyColor2,
        size: 25,
      ),
      onPressed: () {
        context.router.push(ProfileRoute());
      },
    );
  }
}
