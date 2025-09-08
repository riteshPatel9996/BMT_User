import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/feature/profile/screens/taskman/taskman_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../model/taskman_details.dart';

class TaskmanDetailsCard extends StatelessWidget {
  final Taskman taskman;

  const TaskmanDetailsCard({
    required this.taskman,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    
    return Container(
      padding: EdgeInsets.all(isDesktopView ? 32 : 16),
      decoration: BoxDecoration(
        color: 
           const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(isDesktopView ? 8 : 12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Assigned Taskman",
            style: isDesktopView 
                ? appTextTheme.displayMedium?.copyWith(color: AppColors.primary)
                : appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
          ),
          verticalSpaceMedium,
          Row(
            children: [
              Container(
                width: isDesktopView ? 40 : 64,
                height: isDesktopView ? 40 : 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey[300],
                ),
                clipBehavior: Clip.hardEdge,
                child: Image.asset(
                  AppPaths.profileImg,
                  fit: BoxFit.cover,
                ),
              ),
              horizontalSpaceSmall,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      taskman.name ?? (isDesktopView ? '' : 'Taskman Name'),
                      style: isDesktopView
                          ? appTextTheme.titleSmall?.copyWith(color: Colors.black)
                          : appTextTheme.titleSmall?.copyWith(color: Colors.black),
                    ),
                    verticalSpaceSmall,
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: isDesktopView ? const Color(0xffFF9800) : AppColors.orangeColor,
                          size: isDesktopView ? 20 : 24,
                        ),
                        horizontalSpaceTiny,
                        Text(
                          taskman.ratingAvg?.toStringAsFixed(1) ?? (isDesktopView ? '4.8' : '0.0'),
                          style: isDesktopView
                              ? appTextTheme.bodySmall?.copyWith(color: AppColors.secondary)
                              : appTextTheme.headlineSmall?.copyWith(color: AppColors.secondary),
                        ),
                        horizontalSpaceRegular,
                        SvgPicture.asset(
                          SvgPaths.historyIcon,
                          height: isDesktopView ? 20 : null,
                          width: isDesktopView ? 20 : null,
                          color: isDesktopView ? AppColors.thirdColor : null,
                        ),
                        horizontalSpaceTiny,
                        Text(
                          '${taskman.numberHoursCompleted ?? (isDesktopView ? 450 : 0)} hours',
                          style: isDesktopView
                              ? appTextTheme.bodySmall?.copyWith(color: AppColors.secondary)
                              : appTextTheme.headlineSmall?.copyWith(color: Colors.grey[600]),
                        ),
                        if (isDesktopView) ...[
                          const Spacer(),
                          InkWell(
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => TaskmanScreen(taskman: taskman),
                              );
                            },
                            child: Row(
                              children: [
                                Text(
                                  "Know your taskman",
                                  style: appTextTheme.titleLarge?.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 14,
                                  ),
                                ),
                                horizontalSpaceLessThenRegular,
                                const Icon(
                                  weight: 10,
                                  Icons.arrow_forward_ios,
                                  color: AppColors.primary,
                                  size: 12,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (!isDesktopView) ...[
                      verticalSpaceSmall,
                      InkWell(
                        onTap: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => TaskmanScreen(taskman: taskman),
                          );
                        },
                        child: Text(
                          "Know your taskman >",
                          style: appTextTheme.titleSmall
                              ?.copyWith(color: AppColors.primary, fontSize: 14),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}