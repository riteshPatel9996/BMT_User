import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/about_us/about_us_screen.dart';
import 'package:bookmytask/feature/auth/provider/login_provider.dart';
import 'package:bookmytask/feature/auth/repository/auth_repository.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_body.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/profile/shimmer/profile_page_shimmer.dart';
import 'package:bookmytask/feature/profile/widgets/wallet_card_section_widget.dart';
import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/user/provider/fetch_user_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utility/common_bar_model_sheet.dart';
import '../../../core/widgets/loader.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/widgets/web_footer_section.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/profile_menu_item.dart';
import '../widgets/feedback_modelsheet.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  @override
  Widget build(BuildContext context) {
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
                            ProfileBody(
                                initialTabIndex: widget.initialTabIndex),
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
              bottom: false,
              child: ScrollConfiguration(
                behavior:
                    ScrollConfiguration.of(context).copyWith(overscroll: false),
                child: SingleChildScrollView(
                  child: userDetails.when(
                    data: (data) {
                      return SymmetricPadding(
                        vertical: 24,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: ProfileHeaderCard(
                                    name: data.name ?? "",
                                    phoneNumber: data.phoneNumber?.replaceFirst('+91', '+91 ') ?? '+91 1234567890',
                                    onTap: () {
                                      context.router
                                          .push(const EditProfileRoute());
                                    },
                                  ),
                                )
                              ],
                            ),

                            verticalSpaceMediumLarge,
                            const WalletCardSectionWidget(),
                            verticalSpaceMediumLarge,
                            // Rest of the UI
                            ProfileMenuItem(
                              icon: SvgPaths.checklists,
                              title: "Your bookings & plans",
                              onTap: () {
                                context.router
                                    .push(const YourBookingPlaneRoute());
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
                                context.router.push(const BmtWalletRoute());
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
                                context.router.push(const ReferAndEarnRoute());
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
                                context.router.push(const AddressRoute());
                              },
                            ),
                            // verticalSpaceRegular,
                            // const Divider(
                            //   height: 0,
                            //   color: Color(0xff6A6A6A),
                            // ),
                            // verticalSpaceRegular,
                            // ProfileMenuItem(
                            //   icon: SvgPaths.accountBalance,
                            //   title: "Payment methods",
                            //   onTap: () {},
                            // ),
                            verticalSpaceRegular,
                            const Divider(
                              height: 0,
                              color: Color(0xff6A6A6A),
                            ),
                            // verticalSpaceRegular,
                            // ProfileMenuItem( 6
                            //   icon: SvgPaths.idCard,
                            //   title: "Your business details",
                            //   onTap: () {
                            //     context.router
                            //         .push(const EditProfileRoute());
                            //   },
                            // ),
                            // verticalSpaceRegular,
                            // const Divider(
                            //   height: 0,
                            //   color: Color(0xff6A6A6A),
                            // ),
                            // verticalSpaceRegular,
                            // ProfileMenuItem(
                            //   icon: SvgPaths.business,
                            //   title: "Request enterprise services",
                            //   onTap: () {},
                            // ),
                            // verticalSpaceRegular,
                            // const Divider(
                            //   height: 0,
                            //   color: Color(0xff6A6A6A),
                            // ),
                            verticalSpaceRegular,
                            ProfileMenuItem(
                              icon: SvgPaths.supportAgent,
                              title: "Help & support",
                              onTap: () {
                                context.router
                                    .push(const HelpAndSupportRoute());
                              },
                            ),
                            verticalSpaceRegular,
                            // const Divider(
                            //   height: 0,
                            //   color: Color(0xff6A6A6A),
                            // ),
                            // verticalSpaceRegular,
                            // ProfileMenuItem(
                            //   icon: SvgPaths.heartCheck,
                            //   title: "Trust, safety, & reliability",
                            //   onTap: () {
                            //     CommonBarModelSheet.show(
                            //       context: context,
                            //       child: Container(
                            //         padding: const EdgeInsets.all(20),
                            //         child:  Column(
                            //           mainAxisSize: MainAxisSize.min,
                            //           children: [
                            //             Text('Drag me down to close! 👆'),
                            //             // Sheet is already draggable by default
                            //           ],
                            //         ),
                            //       ),
                            //     );
                            //   },
                            // ),
                            // verticalSpaceRegular,
                            const Divider(
                              height: 0,
                              color: Color(0xff6A6A6A),
                            ),
                            verticalSpaceRegular,
                            ProfileMenuItem(
                              icon: SvgPaths.rateReview,
                              title: "Send feedback",
                              onTap: () {
                                FeedbackModelSheet.show(context);
                              },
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
                                        builder: (context) =>
                                            const AboutPage()));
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
                                    actionsPadding: const EdgeInsets.fromLTRB(
                                        20, 0, 20, 16),
                                    content: Text(
                                      'Are you sure you want to logout?',
                                      style: appTextTheme.labelMedium?.copyWith(
                                        color: AppColors.secondary,
                                        fontSize: kIsWeb ? 16 : 16.sp,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    actions: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextButton(
                                              onPressed: () =>
                                                  Navigator.of(context).pop(),
                                              style: TextButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 12),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  side: BorderSide(
                                                    color: Colors.grey.shade300,
                                                    width: 1,
                                                  ),
                                                ),
                                              ),
                                              child: Text(
                                                'Cancel',
                                                style: appTextTheme.titleSmall
                                                    ?.copyWith(
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: TextButton(
                                              onPressed: () async {
                                                await ref
                                                    .read(authServiceProvider)
                                                    .logout();
                                                final signOutResult = await ref
                                                    .read(
                                                        authRepositoryProvider)
                                                    .signOut();
                                                signOutResult.fold(
                                                  (failure) {
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(
                                                      SnackBar(
                                                        content: Text(
                                                            "Error during logout: ${failure.message}"),
                                                        backgroundColor:
                                                            Colors.red,
                                                        behavior:
                                                            SnackBarBehavior
                                                                .floating,
                                                      ),
                                                    );
                                                  },
                                                  (success) {
                                                    ref.read(prefsProvider).clear();
                                                    ref.invalidate(prefsProvider);
                                                    ref.invalidate(fetchCurrentUserProvider);
                                                    context.router.replaceAll(
                                                        [const LoginRoute()]);
                                                  },
                                                );
                                                // final value = await ref.read(authRepositoryProvider).signOut();
                                                // value.fold((l) {
                                                //   ScaffoldMessenger.of(context).showSnackBar(
                                                //     SnackBar(
                                                //       content: Text("Error when try to logout ${l.toString()}"),
                                                //       backgroundColor:Colors.red,
                                                //       behavior: SnackBarBehavior.floating,
                                                //     ),
                                                //   );
                                                // }, (r) async {
                                                // });
                                              },
                                              style: TextButton.styleFrom(
                                                backgroundColor: Colors.red,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 12),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                              ),
                                              child: Text(
                                                'Logout',
                                                style: appTextTheme.titleSmall
                                                    ?.copyWith(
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
                            verticalSpaceRegular,
                            const Divider(
                              height: 0,
                              color: Color(0xff6A6A6A),
                            ),
                            verticalSpaceRegular,
                            ProfileMenuItem(
                              iconData: Icons.delete_outline,
                              title: "Delete Account",
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    contentPadding: const EdgeInsets.all(20),
                                    actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                                    content: Text(
                                      'Are you sure you want to delete your account?',
                                      style: appTextTheme.labelMedium?.copyWith(
                                        color: AppColors.secondary,
                                        fontSize: kIsWeb ? 16 : 16.sp,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    actions: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextButton(
                                              onPressed: () => Navigator.of(dialogContext).pop(),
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
                                                Navigator.of(dialogContext).pop();

                                                final router = context.router;

                                                showDialog(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (context) => const Center(
                                                    child: CircularProgressIndicator(),
                                                  ),
                                                );

                                                final deleteResult = await ref
                                                    .read(profileRepositoryProvider)
                                                    .deleteUser();

                                                if (mounted) {
                                                  Navigator.of(context).pop();
                                                }

                                                deleteResult.fold(
                                                      (failure) {
                                                    if (mounted) {
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                              "Error deleting account: ${failure.message}"),
                                                          backgroundColor: Colors.red,
                                                          behavior: SnackBarBehavior.floating,
                                                        ),
                                                      );
                                                    }
                                                  },
                                                      (success) {
                                                    // Clear preferences
                                                    ref.read(prefsProvider).clear();
                                                    ref.invalidate(prefsProvider);
                                                    ref.invalidate(fetchCurrentUserProvider);
                                                    router.replaceAll([const LoginRoute()]);
                                                  },
                                                );
                                              },
                                              style: TextButton.styleFrom(
                                                backgroundColor: Colors.red,
                                                padding: const EdgeInsets.symmetric(vertical: 12),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                              ),
                                              child: Text(
                                                'Delete Account',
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
                          ],
                        ),
                      );
                    },
                    error: (er, st) =>  CommonErrorWidget(
                      onRetry: () => ref.refresh(fetchCurrentUserProvider),
                    ),
                    loading: () => const ProfilePageShimmer(),
                  ),
                ),
              ),
            ),
          );
  }
}
