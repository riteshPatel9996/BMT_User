import 'package:bookmytask/feature/profile/screens/web_profile_card/address_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/bmt_wallet_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/help_and_support_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/refer_and_earn_web.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/your_booking_and_plans.dart';
import 'package:flutter/material.dart';
import '../../../../../core/constants/paths.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../widgets/profile_menu_item.dart';
import '../paymentCard.dart';
import '../your_information.dart';

class ProfileBody extends StatefulWidget {
  const ProfileBody({required this.maxWidth, super.key});
  final double maxWidth;

  @override
  State<ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<ProfileBody> {
  int selectedIndex = 0;

  Widget _getSelectedContent() {
    switch (selectedIndex) {
      case 0:
        return YourBookingAndPlansCardWeb(maxWidth: widget.maxWidth);
      case 1:
        return BmtWalletWeb(maxWidth: widget.maxWidth);
      case 2:
        return YourInformation(maxWidth: widget.maxWidth);
      case 3:
        return ReferAndEarnWeb(maxWidth: widget.maxWidth);
      case 4:
        return PaymentCard(maxWidth: widget.maxWidth);
      case 5:
        return AddressPageWeb(maxWidth: widget.maxWidth);
      case 6:
        return HelpAndSupportWeb(maxWidth: widget.maxWidth);
      default:
        return YourInformation(maxWidth: widget.maxWidth);
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 700;
    final isMediumScreen = screenWidth >= 700 && screenWidth < 1200;

    return Center(
      child: Container(
        width: screenWidth < 1200 ? screenWidth : screenWidth * 0.85,
        padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
        child: isSmallScreen
            ? SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(width: 1, color: const Color(0xffCACACA)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildProfileMenu(isVertical: true),
                        ],
                      ),
                    ),
                    verticalSpaceRegular,
                    _getSelectedContent(),
                  ],
                ),
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: isMediumScreen ? 200 : 250,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(width: 1, color: const Color(0xffCACACA)),
                      ),
                      child: _buildProfileMenu(isVertical: true),
                    ),
                  ),
                  horizontalSpaceRegular,
                  Expanded(child: _getSelectedContent()),
                ],
              ),
      ),
    );
  }

  Widget _buildProfileMenu({required bool isVertical}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProfileMenuItem(
          icon: SvgPaths.checklists,
          title: "Your bookings & plans",
          isSelected: selectedIndex == 0,
          onTap: () => setState(() => selectedIndex = 0),
        ),
        verticalSpaceSmall,
        const Divider(color: Color(0xff6A6A6A)),
        verticalSpaceSmall,
        ProfileMenuItem(
          icon: SvgPaths.logo,
          title: "BMT wallet",
          isSelected: selectedIndex == 1,
          onTap: () => setState(() => selectedIndex = 1),
        ),
        verticalSpaceSmall,
        const Divider(color: Color(0xff6A6A6A)),
        verticalSpaceSmall,
        ProfileMenuItem(
          icon: SvgPaths.person,
          title: "Your information",
          isSelected: selectedIndex == 2,
          onTap: () => setState(() => selectedIndex = 2),
        ),
        verticalSpaceSmall,
        const Divider(color: Color(0xff6A6A6A)),
        verticalSpaceSmall,
        ProfileMenuItem(
          icon: SvgPaths.partner,
          title: "Refer & earn",
          isSelected: selectedIndex == 3,
          onTap: () => setState(() => selectedIndex = 3),
        ),
        verticalSpaceSmall,
        const Divider(color: Color(0xff6A6A6A)),
        verticalSpaceSmall,
        ProfileMenuItem(
          icon: SvgPaths.accountBalance,
          title: "Payment methods",
          isSelected: selectedIndex == 4,
          onTap: () => setState(() => selectedIndex = 4),
        ),
        verticalSpaceSmall,
        const Divider(color: Color(0xff6A6A6A)),
        verticalSpaceSmall,
        ProfileMenuItem(
          icon: SvgPaths.locationOnn,
          title: "Addresses",
          isSelected: selectedIndex == 5,
          onTap: () => setState(() => selectedIndex = 5),
        ),
        verticalSpaceSmall,
        const Divider(color: Color(0xff6A6A6A)),
        verticalSpaceSmall,
        ProfileMenuItem(
          icon: SvgPaths.supportAgent,
          title: "Help & support",
          isSelected: selectedIndex == 6,
          onTap: () => setState(() => selectedIndex = 6),
        ),
        verticalSpaceSmall,
        const Divider(color: Color(0xff6A6A6A)),
        verticalSpaceSmall,
        ProfileMenuItem(
          icon: SvgPaths.logout,
          title: "Logout",
          isSelected: selectedIndex == 7,
          onTap: () => setState(() => selectedIndex = 7),
        ),
      ],
    );
  }
}
