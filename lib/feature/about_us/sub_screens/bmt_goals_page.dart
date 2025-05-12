import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/text_theme.dart';
import '../../../../../../core/utility/design_utility.dart';
import '../../../../../../core/widgets/symmetric_padding.dart';

@RoutePage()
class BMTGoalsPage extends StatelessWidget {
  const BMTGoalsPage({super.key});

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
                ? MobileBMTGoalBody(isMobile: isMobile)
                : _buildWebLayout())
        : Scaffold(
            body: SafeArea(
              child: SymmetricPadding(
                  vertical: 24,
                  horizontal: 16,
                  child: MobileBMTGoalBody(
                    isMobile: isMobile,
                  )),
            ),
          );
  }

  Widget _buildWebLayout() {
    return Column(
      children: [
        Text(
          "BMT - GOALS",
          style: appTextTheme.titleLarge?.copyWith(fontSize: 48),
        ),
        verticalSpaceMedium,
        Text(
          "Book My Task – Global Objectives and Actions for Large Social Impact",
          style:
              appTextTheme.titleMedium?.copyWith(color: AppColors.orangeColor),
        ),
        verticalSpaceLargest,
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 5,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.2,
          children: const [
            GoalCard(
              icon: SvgPaths.rupeeIcon,
              title: 'No Poverty',
              isIcon: true,
              isPurple: true,
            ),
            GoalCard(
              icon: SvgPaths.grocery,
              title: 'Zero Hunger',
              isPurple: false,
            ),
            GoalCard(
              icon: SvgPaths.volunteer,
              title: 'Good Health\n& Well Being',
              isPurple: true,
            ),
            GoalCard(
              icon: SvgPaths.bookSpark,
              title: 'Quality\nEducation',
              isPurple: false,
            ),
            GoalCard(
              icon: SvgPaths.tempPreferences,
              title: 'Clean Energy',
              isPurple: true,
            ),
            GoalCard(
              icon: SvgPaths.balance,
              title: 'Reduce\nInequality',
              isPurple: false,
            ),
            GoalCard(
              icon: SvgPaths.compost,
              title: 'Sustainability',
              isPurple: true,
            ),
            GoalCard(
              icon: SvgPaths.thermostat,
              title: 'Climate Action',
              isPurple: false,
            ),
            GoalCard(
              icon: SvgPaths.cleanHands,
              title: 'Hygiene &\nSanitisation',
              isPurple: true,
            ),
            GoalCard(
              icon: SvgPaths.diversity,
              title: 'Support Social\nInitiatives',
              isPurple: false,
            ),
          ],
        ),
        verticalSpaceLarge200
      ],
    );
  }
}

class GoalCard extends StatelessWidget {
  final String icon;
  final String title;
  final bool isPurple;
  final bool isIcon;

  const GoalCard({
    super.key,
    required this.icon,
    required this.title,
    required this.isPurple,
    this.isIcon = false,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: isPurple ? AppColors.orangeColor : AppColors.primary,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: SvgPicture.asset(
                icon,
                color: isPurple ? AppColors.primary : AppColors.orangeColor,
              ),
            ),
            Flexible(
              flex: 2,
              child: Text(
                title,
                style: appTextTheme.bodySmall?.copyWith(
                  fontSize: isMobile
                      ? 14
                      : isTablet
                          ? 16
                          : 18,
                  color: const Color(0xff6A6A6A),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                softWrap: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MobileBMTGoalBody extends StatelessWidget {
  MobileBMTGoalBody({required this.isMobile, super.key});
  bool isMobile;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          isMobile
              ? Row(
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
                      'BMT Goals',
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
                )
              : const SizedBox.shrink(),
          verticalSpaceMedium,
          Text(
            'BMT - GOALS',
            style: appTextTheme.titleLarge,
          ),
          verticalSpaceSmall,
          Text(
            'Book My Task\nGlobal Objectives and Actions for Large Social Impact',
            style: appTextTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: AppColors.orangeColor,
            ),
          ),
          verticalSpaceMedium,
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: isMobile ?2 :3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.2,
            children: const [
              GoalCard(
                icon: SvgPaths.rupeeIcon,
                title: 'No Poverty',
                isIcon: true,
                isPurple: true,
              ),
              GoalCard(
                icon: SvgPaths.grocery,
                title: 'Zero Hunger',
                isPurple: false,
              ),
              GoalCard(
                icon: SvgPaths.volunteer,
                title: 'Good Health\n& Well Being',
                isPurple: true,
              ),
              GoalCard(
                icon: SvgPaths.bookSpark,
                title: 'Quality\nEducation',
                isPurple: false,
              ),
              GoalCard(
                icon: SvgPaths.tempPreferences,
                title: 'Clean Energy',
                isPurple: true,
              ),
              GoalCard(
                icon: SvgPaths.balance,
                title: 'Reduce\nInequality',
                isPurple: false,
              ),
              GoalCard(
                icon: SvgPaths.compost,
                title: 'Sustainability',
                isPurple: true,
              ),
              GoalCard(
                icon: SvgPaths.thermostat,
                title: 'Climate Action',
                isPurple: false,
              ),
              GoalCard(
                icon: SvgPaths.cleanHands,
                title: 'Hygiene &\nSanitisation',
                isPurple: true,
              ),
              GoalCard(
                icon: SvgPaths.diversity,
                title: 'Support Social\nInitiatives',
                isPurple: false,
              ),
            ],
          ),
          verticalSpaceLarge
        ],
      ),
    );
  }
}
