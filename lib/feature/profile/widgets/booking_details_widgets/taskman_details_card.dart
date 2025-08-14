import 'package:bookmytask/core/constants/paths.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Assigned Taskman",
            style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
          ),
          verticalSpaceMedium,
          Row(
            children: [
              Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[300],
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: Image.asset(
                    AppPaths.profileImg,
                    fit: BoxFit.cover,
                  )),
              horizontalSpaceSmall,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      taskman.name ?? 'Taskman Name',
                      style: appTextTheme.titleSmall?.copyWith(
                        color: Colors.black,
                      ),
                    ),
                    verticalSpaceSmall,
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: AppColors.orangeColor,
                          size: 24,
                        ),
                        horizontalSpaceTiny,
                        Text(
                          taskman.ratingAvg?.toStringAsFixed(1) ?? '0.0',
                          style: appTextTheme.headlineSmall
                              ?.copyWith(color: AppColors.secondary),
                        ),
                        horizontalSpaceRegular,
                        SvgPicture.asset(
                          SvgPaths.historyIcon,
                        ),
                        horizontalSpaceTiny,
                        Text(
                          '${taskman.numberHoursCompleted ?? 0} hours',
                          style: appTextTheme.headlineSmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    verticalSpaceSmall,
                    InkWell(
                      onTap: () {},
                      child: Text(
                        "Know your taskman >",
                        style: appTextTheme.titleSmall
                            ?.copyWith(color: AppColors.primary, fontSize: 14),
                      ),
                    ),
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