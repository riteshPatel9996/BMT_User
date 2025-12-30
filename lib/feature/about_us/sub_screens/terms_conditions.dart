import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../home/widgets/home_app_bar.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../web_widgets/terms_conditions_body.dart';

@RoutePage()
class TermsAndConditionsPage extends StatelessWidget {
  const TermsAndConditionsPage({super.key});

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
                          padding: EdgeInsets.symmetric(
                              horizontal: isDesktop ? 121 : 16),
                          child: const TermsAndConditionsBody(),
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
          child: TermsAndConditionsBody(),
        ),
      );
    }
  }
}

