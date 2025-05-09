import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../../../../../core/constants/paths.dart';
import '../../../../../../core/utility/design_utility.dart';
import '../../../../../../core/widgets/symmetric_padding.dart';

@RoutePage()
class InvestorRelationsPage extends StatelessWidget {
  const InvestorRelationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return kIsWeb
        ? Padding(
            padding: EdgeInsets.symmetric(
                horizontal: isTablet || isMobile
                    ? 16
                    : MediaQuery.of(context).size.width * .1),
            child: isTablet
                ? const MobileInvestorRelationsBody()
                : _buildWebLayout(),
          )
        : Scaffold(
            body: SafeArea(
              child: SymmetricPadding(
                vertical: 24,
                horizontal: 16,
                child: Column(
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
                          'Investor Relations',
                          style: appTextTheme.titleSmall,
                        ),
                        const Spacer(),
                        SvgPicture.asset(
                          SvgPaths.checklists,
                          color: Colors.black,
                        ),
                        horizontalSpaceSmall,
                        const Icon(Icons.person_outline),
                      ],
                    ),
                    verticalSpaceSmall,
                    const MobileInvestorRelationsBody()
                  ],
                ),
              ),
            ),
          );
  }

  Widget _buildWebLayout() {
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: 300,
                  maxWidth: 300,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    image: const DecorationImage(
                      image: AssetImage(AppPaths.livingHome),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              horizontalSpaceRegular,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "We also help you accomplish the task of achieving a high ROI on your investments!",
                      style: appTextTheme.titleLarge,
                    ),
                    verticalSpaceMedium,
                    Text(
                      """
We’re beyond thrilled to announce that BookMyTask is gearing up for its next big leap! Our mission to make life simpler by redefining how everyday tasks get done is already making waves—and now, we’re ready to take it to the next level.
        
As we expand, we’re on the lookout for visionary investors who are as excited as we are about disrupting the on-demand services industry. If you’ve ever wished you could be part of something game-changing—this is your chance!
        
Interested in learning more? Let’s talk! Reach out to our CEO at ceo@bookmytask.com and let’s explore how we can join forces to shape the future of hassle-free task completion, one click at a time.
        
Thank you for considering BookMyTask as your next big investment adventure. We can’t wait to grow, innovate, and conquer the market with you!  """,
                      style: appTextTheme.labelMedium
                          ?.copyWith(color: AppColors.secondary),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
        verticalSpaceMedium
      ],
    );
  }
}

class MobileInvestorRelationsBody extends StatelessWidget {
  const MobileInvestorRelationsBody({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        child: Column(
          children: [
            verticalSpaceRegular,
            Text(
              "We also help you accomplish the task of achieving a high ROI on your investments!",
              style: appTextTheme.titleLarge,
            ),
            verticalSpaceMedium,
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * .4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: const DecorationImage(
                  image: AssetImage(AppPaths.livingHome),
                  fit: BoxFit.fill,
                ),
              ),
            ),
            verticalSpaceMedium,
            Text(
              """
We're beyond thrilled to announce that BookMyTask is gearing up for its next big leap! Our mission to make life simpler by redefining how everyday tasks get done is already making waves—and now, we're ready to take it to the next level.
                  
As we expand, we're on the lookout for visionary investors who are as excited as we are about disrupting the on-demand services industry. If you've ever wished you could be part of something game-changing—this is your chance!
                  
Interested in learning more? Let's talk! Reach out to our CEO at ceo@bookmytask.com and let's explore how we can join forces to shape the future of hassle-free task completion, one click at a time.
                  
Thank you for considering BookMyTask as your next big investment adventure. We can't wait to grow, innovate, and conquer the market with you!  """,
              style: appTextTheme.headlineSmall
                  ?.copyWith(color: AppColors.secondary),
            ),
            verticalSpaceMedium
          ],
        ),
      ),
    );
  }
}
