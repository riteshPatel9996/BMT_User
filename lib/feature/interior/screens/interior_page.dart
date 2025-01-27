import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/widgets/web_footer_section.dart';
import '../../profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import '../web_widgets/benefits_icons_section.dart';
import '../web_widgets/faq.dart';
import '../web_widgets/how_it_works_section.dart';
import '../web_widgets/unique_features_section.dart';

class InteriorPage extends StatelessWidget {
  const InteriorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          return Column(
            children: [
              const TopNavBarWeb(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ProfileSubHeaderCommon(maxWidth: maxWidth),
                      SizedBox(
                        width: double.infinity,
                        child: Image.asset(
                          AppPaths.interior,
                          fit: BoxFit.cover,
                        ),
                      ),
                      BenefitsIconsSection(maxWidth: maxWidth),
                      HowItWorksSection(maxWidth: maxWidth),
                      verticalSpaceLarge100,
                      Center(
                        child: Text(
                          "Find a style that's right for you & your family!",
                          style: appTextTheme.titleLarge,
                        ),
                      ),
                      verticalSpaceMedium,
                      UniqueFeaturesSection(maxWidth: maxWidth),
                      verticalSpaceLarge100,
                      Center(
                        child: Container(
                          width: MediaQuery.of(context).size.width * .6,
                          padding: const EdgeInsets.symmetric(
                              vertical: 24, horizontal: 16),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: const Color(0xffF2F2F2)),
                          child: const FaqWidget(),
                        ),
                      ),
                      verticalSpaceLarge100,
                      WebFooterSection(width: maxWidth),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
