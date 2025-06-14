import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/about_us/about_us_screen.dart';
import 'package:bookmytask/feature/auth/repository/auth_repository.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/bmt_wallet/bmt_club_wallet.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/edit_profile.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/help_and_support/help_and_support.dart';
import 'package:bookmytask/feature/profile/screens/sub_screens/refer_and_earn/refer_and_earn.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_body.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/widgets/common_model_sheet.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/widgets/web_footer_section.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/wallet_card.dart';
import 'sub_screens/address/address_page.dart';

@RoutePage()
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final userDetails = ref.watch(fetchCurrentUserProvider);
    return kIsWeb
        ? Scaffold(
            backgroundColor: Colors.white,
            body: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  children: [
                    const TopNavBarWeb(),
                    verticalSpaceSemiLarge,
                    const ProfileSubHeaderCommon(),
                    verticalSpaceMediumLarge,
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const ProfileBody(),
                            verticalSpaceLarge100,
                            const WebFooterSection(),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          )
        : Scaffold(
            body: SafeArea(
              child: ScrollConfiguration(
                behavior:
                    ScrollConfiguration.of(context).copyWith(overscroll: false),
                child: SingleChildScrollView(
                  child: SymmetricPadding(
                    vertical: 24,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // InkWell(
                            //     onTap: () {
                            //       Navigator.pop(context);
                            //     },
                            //     child: const Icon(
                            //       Icons.arrow_back_ios,
                            //       size: 20,
                            //       color: AppColors.secondary,
                            //     )),
                            userDetails.when(
                                data: (data) {
                                  return Flexible(
                                    child: ProfileHeaderCard(
                                      name: data.name ?? "",
                                      phoneNumber:
                                          "+91 ${data.phoneNumber ?? '1234567890'} ",
                                      onTap: () {
                                        context.router
                                            .push(const EditProfileRoute());
                                      },
                                    ),
                                  );
                                },
                                error: (er, st) => Text(er.toString()),
                                loading: () =>
                                    const CircularProgressIndicator())
                          ],
                        ),

                        verticalSpaceRegular,
                        Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: WalletCard(
                                      onPressed: () {
                                        context.router
                                            .push(const BmtClubRoute());
                                      },
                                      startColor: const Color(0xff61007D),
                                      endColor: const Color(0xffB000E3),
                                      subtitle: "Savings ₹1,200",
                                      action: "Explore benefits",
                                      icon: Icons.chevron_right,
                                      isTrue: true,
                                      isPrice: false,
                                      isTitle: false),
                                ),
                                horizontalSpaceSmall,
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
                            verticalSpaceSmall,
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
                                horizontalSpaceSmall,
                                Expanded(
                                  child: WalletCard(
                                      startColor: const Color(0xffDFC9E4),
                                      endColor: const Color(0xffDFC9E4),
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
                            context.router.push(const YourBookingPlaneRoute());
                          },
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.logo,
                          title: "BMT wallet",
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const BmtClubWallet()));
                          },
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.partner,
                          title: "Refer & earn",
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const ReferAndEarn()));
                          },
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.locationOnn,
                          title: "Addresses",
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => AddressPage()));
                          },
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.accountBalance,
                          title: "Payment methods",
                          onTap: () {},
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.idCard,
                          title: "Your business details",
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => EditProfilePage()));
                          },
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.business,
                          title: "Request enterprise services",
                          onTap: () {},
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.supportAgent,
                          title: "Help & support",
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => HelpAndSupport()));
                          },
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.heartCheck,
                          title: "Trust, safety, & reliability",
                          onTap: () {},
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.rateReview,
                          title: "Send feedback",
                          onTap: () {},
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.info,
                          title: "About",
                          onTap: () {
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const AboutPage()));
                          },
                        ),
                        verticalSpaceRegular,
                        const Divider(
                          height: 0,
                          color: Color(0xff6A6A6A),
                        ),
                        verticalSpaceRegular,
                        ProfileMenuItem(
                          icon: SvgPaths.logout,
                          title: "Logout",
                          onTap: () async {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                contentPadding: const EdgeInsets.all(20),
                                actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                                content: Text(
                                  'Are you sure you want to logout?',
                                  style: appTextTheme.labelMedium?.copyWith(
                                    color: AppColors.secondary,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                actions: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextButton(
                                          onPressed: () => Navigator.of(context).pop(),
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                              side: BorderSide(
                                                color: Colors.grey.shade300,
                                                width: 1,
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            'Cancel',
                                            style: appTextTheme.titleSmall?.copyWith(
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TextButton(
                                          onPressed: () async {
                                            final value = await ref
                                                .read(authRepositoryProvider)
                                                .signOut();
                                            value.fold((l) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                      "Error when try to logout ${l.toString()}"),
                                                  backgroundColor: Colors.red,
                                                  behavior: SnackBarBehavior.floating,
                                                ),
                                              );
                                            }, (r) {
                                              ref.invalidate(fetchCurrentUserProvider);
                                              ref.invalidate(authRepositoryProvider);
                                              ref.invalidate(prefsProvider);
                                              context.router
                                                  .replace(const EmailLoginRoute());
                                            });
                                          },
                                          style: TextButton.styleFrom(
                                            backgroundColor: Colors.red,
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: Text(
                                            'Logout',
                                            style: appTextTheme.titleSmall?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        // ProfileMenuItem(
                        //   icon: SvgPaths.logout,
                        //   title: "Logout",
                        //   onTap: () async {
                        //     final value =
                        //         await ref.read(authRepositoryProvider).signOut();
                        //     value.fold((l) {
                        //       ScaffoldMessenger.of(context).showSnackBar(
                        //         SnackBar(
                        //           content: Text(
                        //               "Error when try to login ${l.toString()}"),
                        //           backgroundColor: Colors.red,
                        //           behavior: SnackBarBehavior.floating,
                        //         ),
                        //       );
                        //     }, (r) {
                        //       context.router.replace(const EmailLoginRoute());
                        //     });
                        //   },
                        // ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
  }
}
