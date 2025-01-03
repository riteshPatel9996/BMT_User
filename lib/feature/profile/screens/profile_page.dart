import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/profile/screens/edit_profile.dart';
import 'package:bookmytask/feature/profile/screens/your_booking_plane.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/text_theme.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/wallet_card.dart';

@RoutePage()
class ProfilePage extends StatelessWidget {
  ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: SymmetricPadding(
            vertical: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 ProfileHeaderCard(
                  name: "Ishita Singla",
                  phoneNumber: "+91 93849 82928",
                  onTap: (){
                    Navigator.push(context, MaterialPageRoute(builder: (context)=>EditProfilePage() ));
                  },
                ),
                verticalSpaceRegular,
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: WalletCard(
                              startColor: const Color(0xff61007D),
                              endColor: const Color(0xffB000E3),
                              title: "BookMyTask",
                              subtitle: "Savings ₹1,200",
                              action: "Explore benefits",
                              icon: Icons.chevron_right,
                              isTrue: true,
                              isPrice: false,
                              isTitle: false),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: WalletCard(
                              startColor: const Color(0xffFFBB00),
                              endColor: const Color(0xffFF9800),
                              title: "Your wallet balance",
                              subtitle: "₹0",
                              action: "Add money",
                              icon: Icons.chevron_right,
                              isTrue: false,
                              isPrice: false,
                              isTitle: false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: WalletCard(
                            startColor: Color(0xffF2F2F2),
                            endColor: Color(0xffF2F2F2),
                            title: "Earned via referrals",
                            subtitle: "₹0",
                            action: "Start earning",
                            icon: Icons.chevron_right,
                            isTrue: false,
                            isTitle: true,
                            isPrice: false,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: WalletCard(
                              startColor: Color(0xffDFC9E4),
                              endColor: Color(0xffDFC9E4),
                              title: "Curated deals just for you",
                              action: "Feel lucky today",
                              icon: Icons.chevron_right,
                              isTrue: false,
                              isTitle: true,
                              isPrice: true),
                        ),
                      ],
                    ),
                  ],
                ),
                verticalSpaceMediumLarge,
                // Rest of the UI
                ProfileMenuItem(
                  icon: SvgPaths.checklists,
                  title: "Your bookings & plans",
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context)=> const YourBookingPlane()));
                  },
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.logo,
                  title: "BMT wallet",
                  onTap: () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.partner,
                  title: "Refer & earn",
                  onTap: () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.locationOnn,
                  title: "Addresses",
                  onTap: () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.accountBalance,
                  title: "Payment methods",
                  onTap: () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.idCard,
                  title: "Your business details",
                  onTap: () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.business,
                  title: "Request enterprise services",
                  onTap: () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.supportAgent,
                  title: "Help & support",
                  onTap: () {},
                ),
                verticalSpaceMediumLarge,
                Center(
                    child: Text(
                  "The Task Masters Community!",
                  style: appTextTheme.titleMedium,
                )),
                verticalSpaceRegular,
                ProfileMenuItem(
                  icon: SvgPaths.heartCheck,
                  title: "Trust, safety, & reliability",
                  onTap: () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.rateReview,
                  title: "Send feedback",
                  onTap: () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.info,
                  title: "About",
                  onTap: () {},
                ),
                const Divider(
                  color: Color(0xff6A6A6A),
                ),
                ProfileMenuItem(
                  icon: SvgPaths.logout,
                  title: "Logout",
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
