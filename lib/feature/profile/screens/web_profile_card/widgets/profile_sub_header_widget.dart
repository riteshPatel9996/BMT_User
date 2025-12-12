import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/search_profile_bar.dart';
import 'package:bookmytask/feature/task/widgets/cart_icon_with_count.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/provider/guest_login_provider.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../auth/widgets/login_web_modal.dart';

class ProfileSubHeaderCommon extends ConsumerStatefulWidget {
  const ProfileSubHeaderCommon({super.key});

  @override
  ConsumerState<ProfileSubHeaderCommon> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends ConsumerState<ProfileSubHeaderCommon> {
  String selectedCity = 'Mumbai';
  final List<String> cities = ['Mumbai', 'Thane', 'Pune'];


  Widget _buildLogo({required double height}) {
    return InkWell(
      splashColor: Colors.transparent,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      onTap: (){
        final currentRoute = context.router.current.name;
        if (currentRoute != HomeRoute.name) {
          context.router.replace(const HomeRoute());
        }
      },
      child: SvgPicture.asset(
        SvgPaths.bookMyTask,
        height: height,
      ),
    );
  }

  Widget _buildCityDropdown(bool isMobile, bool isTablet) {
    final fontSize = isMobile ? 16.0 : isTablet ? 20.0 : 24.0;
    
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: selectedCity,
        icon: Icon(
          Icons.keyboard_arrow_down,
          size: fontSize,
          color: AppColors.greyColor2,
        ),
        style: appTextTheme.titleMedium?.copyWith(
          fontSize: fontSize,
          color: AppColors.greyColor2,
          fontWeight: FontWeight.w400,
        ),
        items: cities.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() => selectedCity = value);
          }
        },
      ),
    );
  }

  Widget _buildAllServicesButton(bool isMobile,bool isTablet) {
    return InkWell(
      onTap: () {},
      child: Text(
        'All Services',
        style: appTextTheme.titleMedium?.copyWith(
          fontSize: isMobile ? 16 : isTablet ?20 :24,
          fontWeight: FontWeight.w400,
          color: AppColors.greyColor2,
        ),
      ),
    );
  }

  // Widget _buildNotificationBadge({double iconSize = 20, double? iconWidth}) {
  //   return Stack(
  //     clipBehavior: Clip.none,
  //     children: [
  //       IconButton(
  //         onPressed: () {},
  //         icon: SvgPicture.asset(
  //           SvgPaths.checklistPurple,
  //           height: iconSize,
  //           width: iconWidth ?? iconSize,
  //           color: AppColors.primary,
  //         ),
  //       ),
  //       Positioned(
  //         right: -4,
  //         top: -2,
  //         child: Container(
  //           padding: const EdgeInsets.all(6),
  //           decoration: const BoxDecoration(
  //             color: Color(0xffFF9800),
  //             shape: BoxShape.circle,
  //           ),
  //           child: Text('2', style: appTextTheme.headlineSmall),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildProfileIcon(bool isMobile,bool isTablet, WidgetRef ref) {
    return InkWell(
      splashColor: Colors.transparent,
      focusColor: Colors.transparent,
      hoverColor: Colors.transparent,
      onTap: (){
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
      },
      child: Icon(
        Icons.person_outline,
        color: AppColors.greyColor2,
        size: isMobile ? 20 : isTablet ? 24 :  30,
      ),
    );
  }

  Widget _buildSpacing(bool isMobile) {
    return isMobile ? horizontalSpaceTiny : horizontalSpaceSmall;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenWidth = MediaQuery.of(context).size.width;
    
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile || isTablet ? screenWidth * .02 : 120.0,
      ),
      child: isMobile || isTablet 
          ? _buildMobileLayout(isMobile,isTablet)
          : _buildDesktopLayout(isMobile, isTablet,ref),
    );
  }

  Widget _buildMobileLayout(bool isMobile, isTablet) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildLogo(height: isMobile ? 25 : 35),
            if (isMobile)
              Flexible(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minWidth: constraints.maxWidth),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            _buildCityDropdown(isMobile,isTablet),
                            _buildSpacing(isMobile),
                            _buildAllServicesButton(isMobile,isTablet),
                            _buildSpacing(isMobile),
                            const CartIconWithCount(),
                            horizontalSpaceRegular,
                            // _buildSpacing(isMobile),
                            _buildProfileIcon(isMobile, isTablet,ref),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              )
            else
              Row(
                children: [
                  _buildCityDropdown(isMobile,isTablet),
                  _buildSpacing(isMobile),
                  _buildAllServicesButton(isMobile,isTablet),
                  _buildSpacing(isMobile),
                  const CartIconWithCount(),
                  horizontalSpaceRegular,
                  // _buildSpacing(isMobile),
                  _buildProfileIcon(isMobile, isTablet,ref),
                ],
              )
          ],
        ),
        verticalSpaceRegular,
        Padding(
          padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.of(context).size.width * .04),
          child: const SearchProfileBar(),
        ),
      ],
    );
  }

  Widget _buildDesktopLayout(bool isMobile, bool isTablet,WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLogo(height: 40),
        horizontalSpaceRegular,
        const Expanded(child: SearchProfileBar()),
        horizontalSpaceRegular,
        Row(
          children: [
            _buildCityDropdown(isMobile, isTablet),
            horizontalSpaceRegular,
            _buildAllServicesButton(isMobile,isTablet),
            horizontalSpaceMedium,
            const CartIconWithCount(),
            horizontalSpaceMedium,
            _buildProfileIcon(isMobile,isTablet,ref),
          ],
        )
      ],
    );
  }
}
