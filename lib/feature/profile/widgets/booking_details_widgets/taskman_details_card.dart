import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/feature/profile/model/rating_model.dart';
import 'package:bookmytask/feature/profile/screens/taskman/taskman_screen.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/dialogs/rating_model_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../model/taskman_details.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TaskmanDetailsCard extends StatelessWidget {
  final List<Taskman> taskmen;
  final bool isTaskCompleted;
  final int bookingId;

  const TaskmanDetailsCard({
    required this.taskmen,
    required this.isTaskCompleted,
    required this.bookingId,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    return Container(
      padding: EdgeInsets.all(isDesktopView ? 32 : 16),
      decoration: BoxDecoration(
        color: const Color(0XFFF2F2F2),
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
          Column(
            children: taskmen
                .map((taskman) => TaskmanCard(
                      isDesktopView: isDesktopView,
                      taskman: taskman,
                      isTaskCompleted: isTaskCompleted,
                      rating: taskman.rating,
                      bookingId: bookingId,
                      isNotLast: taskman != taskmen.last,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class TaskmanCard extends StatelessWidget {
  const TaskmanCard({
    super.key,
    required this.isDesktopView,
    required this.taskman,
    required this.isTaskCompleted,
    required this.rating,
    required this.bookingId,
    required this.isNotLast,
  });

  final bool isDesktopView;
  final Taskman taskman;
  final bool isTaskCompleted;
  final RatingModel? rating;
  final int bookingId;
  final bool isNotLast;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                        : appTextTheme.titleSmall
                            ?.copyWith(color: Colors.black),
                  ),
                  verticalSpaceSmall,
                  RatingStatusWithContent(
                      isDesktopView: isDesktopView,
                      taskman: taskman,
                      isTaskCompleted: isTaskCompleted,
                      rating: rating,
                      bookingId: bookingId),
                  if (!isDesktopView && !isTaskCompleted && rating == null) ...[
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
                            ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 14 : 14.sp),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (isNotLast) ...[
          verticalSpaceMedium,
          const Divider(
            height: 1,
            color: AppColors.greyColor2,
          ),
          verticalSpaceMedium,
        ],
      ],
    );
  }
}

class RatingStatusWithContent extends StatelessWidget {
  const RatingStatusWithContent({
    super.key,
    required this.isDesktopView,
    required this.taskman,
    required this.isTaskCompleted,
    required this.rating,
    required this.bookingId,
  });

  final bool isDesktopView;
  final Taskman taskman;
  final bool isTaskCompleted;
  final RatingModel? rating;
  final int bookingId;

  @override
  Widget build(BuildContext context) {
    if (!isTaskCompleted) {
      return Row(
        children: [
          Icon(
            Icons.star,
            color: AppColors.thirdColor,
            size: isDesktopView ? 20 : 24,
          ),
          horizontalSpaceTiny,
          Text(
            taskman.ratingAvg?.toStringAsFixed(1) ??
                (isDesktopView ? '4.8' : '0.0'),
            style: isDesktopView
                ? appTextTheme.bodySmall?.copyWith(color: AppColors.secondary)
                : appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary),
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
                      fontSize: kIsWeb ? 14 : 14.sp,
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
      );
    } else if (isTaskCompleted && rating == null) {
      return Column(
        children: [
          Row(
            children: List.generate(
                5,
                (index) => const Icon(Icons.star_border,
                    color: AppColors.thirdColor, size: 24)),
          ),
          verticalSpaceTiny,
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => RatingModelSheet(
                    bookingId: bookingId,
                    isPackage: false,
                    taskmanId: taskman.id),
              );
            },
            child: Row(
              children: [
                Text("Rate your taskman",
                    style: appTextTheme.titleSmall?.copyWith(fontSize: kIsWeb ? 14 : 14.sp)),
                horizontalSpaceSmall,
                const Icon(Icons.arrow_forward_ios,
                    color: AppColors.primary, size: 12),
              ],
            ),
          )
        ],
      );
    }

    return const SizedBox.shrink();
  }
}
