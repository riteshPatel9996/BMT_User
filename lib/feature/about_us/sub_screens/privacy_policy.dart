import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../home/widgets/home_app_bar.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/widgets/web_footer_section.dart';
import '../web_widgets/policy_body.dart';

@RoutePage()
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    if (kIsWeb) {
      return Scaffold(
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
                         Padding(
                              padding: EdgeInsets.symmetric(horizontal: isDesktop ? 121 : 16),
                          child:  const PrivacyPolicyBody(title: "Privacy Policy",),
                        ),
                        verticalSpaceSmall,
                        const WebFooterSection()
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    } else {
      return const Scaffold(
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: PrivacyPolicyBody(title: "Privacy Policy",),
        ),
      );
    }
  }
}
