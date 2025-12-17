import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/widgets/web_footer_section.dart';
import '../../profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import '../web_widgets/benefits_icons_section.dart';
import '../web_widgets/faq.dart';
import '../web_widgets/home_owner.dart';
import '../web_widgets/how_it_works_section.dart';
import '../web_widgets/unique_features_section.dart';
import '../web_widgets/benefits_section.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class InteriorPage extends StatelessWidget {
  const InteriorPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          return Column(
            children: [
              const TopNavBarWeb(),
              verticalSpaceSemiLarge,
              const ProfileSubHeaderCommon(),
              verticalSpaceMediumLarge,
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Image.asset(
                              AppPaths.interior,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: Column(
                              children: [
                                verticalSpaceSemiLarge,
                                Text("Design with Purpose, Live with Passion",style: appTextTheme.titleLarge?.copyWith(fontSize: kIsWeb ? 32 : 32.sp),),
                                verticalSpaceLessThanRegular,
                                Text("A one stop solution for your interior design",style: appTextTheme.titleMedium?.copyWith(
                                    fontSize: kIsWeb ? 24 : 24.sp,
                                    color: AppColors.secondary
                                ),),
                                verticalSpaceMediumLarge,
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 12),
                                  decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(8)
                                  ),
                                  child: Text("Schedule My Free Consultation",style: appTextTheme.titleMedium?.copyWith(
                                      fontSize: kIsWeb ? 24 : 24.sp,
                                      color: Colors.white
                                  ),),
                                )
                              ],
                            ),
                          ),

                        ],
                      ),
                      verticalSpaceMediumLarge,
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 121.0),
                        child: BenefitsIconsSection(),
                      ),
                      verticalSpaceLarge100,
                      HowItWorksSection(maxWidth: maxWidth),
                      verticalSpaceLarge100,
                      Center(
                        child: Text(
                          "Find a style that's right for you & your family!",
                          style:isMobile? appTextTheme.labelMedium?.copyWith(color: AppColors.primary) : isTablet ? appTextTheme.titleMedium :appTextTheme.titleLarge,
                        ),
                      ),
                      verticalSpaceMediumLarge,

                      verticalSpaceMedium,
                      ProudHomeOwners(maxWidth: screenWidth,),
                      verticalSpaceLarge200,
                      verticalSpaceLarge100,
                      BenefitsSection(maxWidth: screenWidth),
                      verticalSpaceLargest,
                      UniqueFeaturesSection(maxWidth: screenWidth),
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
                      WebFooterSection(),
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
