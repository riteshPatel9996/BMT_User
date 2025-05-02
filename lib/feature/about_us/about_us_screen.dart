import 'package:auto_route/annotations.dart';
import 'package:bookmytask/feature/about_us/sub_screens/bmt_goals_page.dart';
import 'package:bookmytask/feature/about_us/sub_screens/hello_bmt_page.dart';
import 'package:bookmytask/feature/about_us/sub_screens/investor_relations_page.dart';
import 'package:bookmytask/feature/home/widgets/home_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/widgets/symmetric_padding.dart';
import '../home/widgets/top_nav_bar_web.dart';
import 'web_widgets/about_us_body.dart';

@RoutePage()
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return kIsWeb
        ? Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              const TopNavBarWeb(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HomeAppBar(),
                      AboutUsBody(
                        maxWidth: constraints.maxWidth,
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
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      size: 20,
                      Icons.arrow_back_ios_new_rounded,
                      color: Color(0xff6A6A6A),
                    ),
                  ),
                  Text(
                    'About',
                    style: appTextTheme.titleSmall,
                  ),
                ],
              ),
              verticalSpaceMedium,
              aboutMenuItem(
                title: "Hello BMT!",
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const HelloBMTPage()));
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,
              aboutMenuItem(
                title: "BMT GOALS",
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const BMTGoalsPage()));
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,
              aboutMenuItem(
                title: "Investor relations",
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                          const InvestorRelationsPage()));
                },
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,
              aboutMenuItem(
                title: "Partner with us",
                onTap: () {},
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,
              aboutMenuItem(
                title: "Terms of Service",
                onTap: () {},
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,
              aboutMenuItem(
                title: "Privacy Policy",
                onTap: () {},
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,
              aboutMenuItem(
                title: "Terms & Conditions",
                onTap: () {},
              ),
              const Divider(
                color: Color(0xff6A6A6A),
              ),
              verticalSpaceRegular,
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
            color: Color(0xffCACACA),
          )
        ],
      ),
    );
  }
}
