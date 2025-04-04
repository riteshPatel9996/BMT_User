import 'package:auto_route/annotations.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/text_theme.dart';
import '../../../../../../core/utility/design_utility.dart';
import '../../../../../../core/widgets/symmetric_padding.dart';

@RoutePage()
class BMTGoalsPage extends StatelessWidget {
  const BMTGoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                    'BMT Goals',
                    style: appTextTheme.titleSmall,
                  ),
                  const Spacer(),
                  SvgPicture.asset(SvgPaths.checklists,color: Colors.black,),
                  horizontalSpaceSmall,
                  const Icon(Icons.person_outline),
                ],
              ),
              verticalSpaceMedium,
              Text(
                'BMT - GOALS',
                style: appTextTheme.titleLarge,
              ),
              verticalSpaceSmall,
              Text(
                'Book My Task',
                style: appTextTheme.bodySmall?.copyWith(
                  color: AppColors.orangeColor,
                ),
              ),
              Text(
                'Global Objectives and Actions for Large Social Impact',
                style: appTextTheme.bodySmall?.copyWith(
                  color: const Color(0xff6A6A6A),
                ),
              ),
              verticalSpaceMedium,
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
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
                      icon:SvgPaths.tempPreferences,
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
              ),
            ],
          ),
        ),
      ),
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
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: isPurple ? AppColors.orangeColor : AppColors.primary,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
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
            Text(
              title,
              style: appTextTheme.bodySmall?.copyWith(
                fontSize: 18,
                color: Color(0xff6A6A6A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
