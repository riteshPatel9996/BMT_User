import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/feature/about_us/sub_screens/privacy_policy.dart';
import 'package:bookmytask/feature/home/widgets/home_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../home/widgets/top_nav_bar_web.dart';
import 'web_widgets/about_us_body.dart';

@RoutePage()
class AboutPage extends StatelessWidget {
  const AboutPage({super.key, this.initialTabIndex});

  final int? initialTabIndex;

  @override
  Widget build(BuildContext context) {
    return kIsWeb
        ? Scaffold(
            backgroundColor: Colors.white,
            body: LayoutBuilder(
              builder: (context, constraints) {
                return Column(
                  children: [
                    const TopNavBarWeb(
                      aboutUs: true,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            verticalSpaceSemiLarge,
                            const HomeAppBar(),
                            verticalSpaceSemiLarge,
                            AboutUsBody(
                              initialTabIndex: initialTabIndex,
                            ),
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
              child: SymmetricPadding(
                vertical: 24,
                horizontal: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 16,
                            color: AppColors.secondary,
                          ),
                        ),
                        horizontalSpaceTiny,
                        Text(
                          'About',
                          style: appTextTheme.titleSmall,
                        ),
                      ],
                    ),
                    verticalSpaceSmall,
                    aboutMenuItem(
                      title: "Hello BMT!",
                      onTap: () {
                        context.router.push(const HelloBMTRoute());
                      },
                    ),
                    const Divider(
                      height: 0,
                      color: Color(0xff6A6A6A),
                    ),
                    aboutMenuItem(
                      title: "BMT GOALS",
                      onTap: () {
                        context.router.push(const BMTGoalsRoute());
                      },
                    ),
                    const Divider(
                      height: 0,
                      color: Color(0xff6A6A6A),
                    ),
                    aboutMenuItem(
                      title: "Investor relations",
                      onTap: () {
                        context.router.push(const InvestorRelationsRoute());
                      },
                    ),
                    const Divider(
                      height: 0,
                      color: Color(0xff6A6A6A),
                    ),
                    aboutMenuItem(
                      title: "Partner with us",
                      onTap: () {},
                    ),
                    const Divider(
                      height: 0,
                      color: Color(0xff6A6A6A),
                    ),
                    aboutMenuItem(
                      title: "Terms of Service",
                      onTap: () {
                        context.router.push(const TermsServiceRoute());
                        },
                    ),
                    const Divider(
                      height: 0,
                      color: Color(0xff6A6A6A),
                    ),
                    aboutMenuItem(
                      title: "Privacy Policy",
                      onTap: () {
                        context.router.push(const PrivacyPolicyRoute());
                      },
                    ),
                    const Divider(
                      height: 0,
                      color: Color(0xff6A6A6A),
                    ),
                    aboutMenuItem(
                      title: "Terms & Conditions",
                      onTap: () {
                        context.router.push(const TermsAndConditionsRoute());
                      },
                    ),
                    const Divider(
                      height: 0,
                      color: Color(0xff6A6A6A),
                    ),
                    aboutMenuItem(
                      title: "Anti-discriminatory Policy",
                      onTap: () {},
                    ),
                    verticalSpaceLarge
                  ],
                ),
              ),
            ),
          );
  }

  Widget aboutMenuItem({required String title, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: appTextTheme.bodySmall
                  ?.copyWith(color: const Color(0xff6A6A6A)),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 20,
              color: Color(0xffCACACA),
            )
          ],
        ),
      ),
    );
  }
}
