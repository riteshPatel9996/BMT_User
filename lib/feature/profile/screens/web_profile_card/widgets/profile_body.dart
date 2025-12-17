import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/auth/repository/auth_repository.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/address_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/bmt_wallet_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/help_and_support_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/refer_and_earn_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/your_booking_and_plans.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../widgets/profile_menu_item.dart';
import '../your_information.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileBody extends ConsumerStatefulWidget {
  const ProfileBody({ super.key, this.initialTabIndex = 0});
  
  final int initialTabIndex;

  @override
  ConsumerState<ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends ConsumerState<ProfileBody> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialTabIndex;
  }

  Widget _getSelectedContent() {
    switch (selectedIndex) {
      case 0:
        return YourBookingAndPlansCardWeb(
          onWalletTap: () => setState(() => selectedIndex = 1),
          onReferEarnTap: () => setState(() => selectedIndex = 3),
        );
      case 1:
        return BmtWalletWeb(
          onWalletTap: () => setState(() => selectedIndex = 1),
          onReferEarnTap: () => setState(() => selectedIndex = 3),
        );
      case 2:
        return YourInformation(
          onWalletTap: () => setState(() => selectedIndex = 1),
          onReferEarnTap: () => setState(() => selectedIndex = 3),
        );
      case 3:
        return ReferAndEarnWeb(
          onWalletTap: () => setState(() => selectedIndex = 1),
          onReferEarnTap: () => setState(() => selectedIndex = 3),
        );
      // case 4:
      //   return PaymentCard();
      case 4:
        return AddressPageWeb(
          onWalletTap: () => setState(() => selectedIndex = 1),
          onReferEarnTap: () => setState(() => selectedIndex = 3),
        );
      case 5:
        return HelpAndSupportWeb(
          onWalletTap: () => setState(() => selectedIndex = 1),
          onReferEarnTap: () => setState(() => selectedIndex = 3),
        );
      default:
        return YourInformation(
          onWalletTap: () => setState(() => selectedIndex = 1),
          onReferEarnTap: () => setState(() => selectedIndex = 3),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: isMobile
              ? 16
              : isTablet
                  ? 18
                  : 121),
      child: isTablet ? _buildMobileTabletView(isMobile) : _buildDesktopView(),
    );
  }

  // Desktop view layout
  Widget _buildDesktopView() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 261,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(5),
            border: Border.all(width: 1, color: const Color(0xffCACACA)),
          ),
          child: _buildProfileMenu(isVertical: true),
        ),
        horizontalSpaceRegular,
        Expanded(child: _getSelectedContent()),
      ],
    );
  }

  _buildMobileTabletView(bool isMobile) {
    final menuItems = [
      ProfileMenuItem(
        icon: SvgPaths.checklistsWhite,
        title: "Your bookings & plans",
        isSelected: selectedIndex == 0,
        onTap: () => setState(() => selectedIndex = 0),
      ),
      ProfileMenuItem(
        icon: SvgPaths.logo,
        title: "BMT wallet",
        isSelected: selectedIndex == 1,
        onTap: () => setState(() => selectedIndex = 1),
      ),
      ProfileMenuItem(
        icon: SvgPaths.person,
        title: "Your information",
        isSelected: selectedIndex == 2,
        onTap: () => setState(() => selectedIndex = 2),
      ),
      ProfileMenuItem(
        icon: SvgPaths.partner,
        title: "Refer & earn",
        isSelected: selectedIndex == 3,
        onTap: () => setState(() => selectedIndex = 3),
      ),
      // ProfileMenuItem(
      //   icon: SvgPaths.accountBalance,
      //   title: "Payment methods",
      //   isSelected: selectedIndex == 4,
      //   onTap: () => setState(() => selectedIndex = 4),
      // ),
      ProfileMenuItem(
        icon: SvgPaths.locationOnn,
        title: "Addresses",
        isSelected: selectedIndex == 4,
        onTap: () => setState(() => selectedIndex = 4),
      ),
      ProfileMenuItem(
        icon: SvgPaths.supportAgent,
        title: "Help & support",
        isSelected: selectedIndex == 5,
        onTap: () => setState(() => selectedIndex = 5),
      ),
      ProfileMenuItem(
        icon: SvgPaths.logout,
        title: "Logout",
        isSelected: selectedIndex == 6,
        onTap: () => _showLogoutConfirmationDialog(),
      ),
    ];

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          height: 40,
          width: double.infinity,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const PageScrollPhysics(), // enables snapping
            itemCount: menuItems.length,
            separatorBuilder: (context, index) => Container(
              width: 1,
              margin: EdgeInsets.symmetric(
                  vertical: 6, horizontal: isMobile ? 10 : 15),
              color: Colors.grey.shade300, // or theme-based color
            ),
            itemBuilder: (context, index) => SizedBox(
              width: 40,
              child: Center(
                child: menuItems[index],
              ),
            ),
          ),
        ),
        _getSelectedContent(),
      ],
    );
  }

  Widget _buildProfileMenu({required bool isVertical}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileMenuItem(
          icon: SvgPaths.checklistsWhite,
          title: "Your bookings & plans",
          isSelected: selectedIndex == 0,
          onTap: () => setState(() => selectedIndex = 0),
        ),
        verticalSpaceRegular,
        const Divider(
          color: Color(0xff6A6A6A),
          height: 0,
        ),
        verticalSpaceRegular,
        ProfileMenuItem(
          icon: SvgPaths.logo,
          title: "BMT wallet",
          isSelected: selectedIndex == 1,
          onTap: () => setState(() => selectedIndex = 1),
        ),
        verticalSpaceRegular,
        const Divider(
          color: Color(0xff6A6A6A),
          height: 0,
        ),
        verticalSpaceRegular,
        ProfileMenuItem(
          icon: SvgPaths.person,
          title: "Your information",
          isSelected: selectedIndex == 2,
          onTap: () => setState(() => selectedIndex = 2),
        ),
        verticalSpaceRegular,
        const Divider(
          color: Color(0xff6A6A6A),
          height: 0,
        ),
        verticalSpaceRegular,
        ProfileMenuItem(
          icon: SvgPaths.partner,
          title: "Refer & earn",
          isSelected: selectedIndex == 3,
          onTap: () => setState(() => selectedIndex = 3),
        ),
        // verticalSpaceRegular,
        // const Divider(
        //   color: Color(0xff6A6A6A),
        //   height: 0,
        // ),
        // verticalSpaceRegular,
        // ProfileMenuItem(
        //   icon: SvgPaths.accountBalance,
        //   title: "Payment methods",
        //   isSelected: selectedIndex == 4,
        //   onTap: () => setState(() => selectedIndex = 4),
        // ),
        verticalSpaceRegular,
        const Divider(
          color: Color(0xff6A6A6A),
          height: 0,
        ),
        verticalSpaceRegular,
        ProfileMenuItem(
          icon: SvgPaths.locationOnn,
          title: "Addresses",
          isSelected: selectedIndex == 4,
          onTap: () => setState(() => selectedIndex = 4),
        ),
        verticalSpaceRegular,
        const Divider(
          color: Color(0xff6A6A6A),
          height: 0,
        ),
        verticalSpaceRegular,
        ProfileMenuItem(
          icon: SvgPaths.supportAgent,
          title: "Help & support",
          isSelected: selectedIndex == 5,
          onTap: () => setState(() => selectedIndex = 5),
        ),
        verticalSpaceRegular,
        const Divider(
          color: Color(0xff6A6A6A),
          height: 0,
        ),
        verticalSpaceRegular,
        ProfileMenuItem(
          icon: SvgPaths.logout,
          title: "Logout",
          isSelected: selectedIndex == 6,
          onTap: () => _showLogoutConfirmationDialog(),
        ),
      ],
    );
  }

  void _handleLogout() async {
    final value = await ref.read(authRepositoryProvider).signOut();
    value.fold((l) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error when try to login ${l.toString()}"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }, (r) {
      context.router.replaceAll([const LoginRoute()]);
      // context.router.replaceAll([const EmailLoginRoute()]);
    });
  }

  void _showLogoutConfirmationDialog() {
    showDialog(
        context: context,
        builder: (context) {
          return CommonWebModalSheet(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Confirm Logout',
                  style: appTextTheme.displayMedium
                      ?.copyWith(color: AppColors.primary),
                ),
                verticalSpaceRegular,
                Text(
                  'Are you sure you want to logout?',
                  style: appTextTheme.displaySmall
                      ?.copyWith(color: AppColors.secondary),
                ),
                verticalSpaceRegular,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .1,
                      height: 48,
                      child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            "Cancel",
                            style: appTextTheme.displaySmall?.copyWith(
                              fontSize: kIsWeb ? 20 : 20.sp,
                              color: Colors.white,
                            ),
                          )),
                    ),
                    horizontalSpaceRegular,
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .1,
                      height: 48,
                      child: ElevatedButton(
                          onPressed: () {
                            _handleLogout();
                          },
                          child: Text(
                            "Logout",
                            style: appTextTheme.displaySmall?.copyWith(
                              fontSize: kIsWeb ? 20 : 20.sp,
                              color: Colors.white,
                            ),
                          )),
                    ),
                  ],
                )
              ],
            ),
          );
        });
  }
}
