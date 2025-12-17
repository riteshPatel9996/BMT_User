import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

@RoutePage()
class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _showAllItems = false;

  final List<TaskItem> tasks = const [
    TaskItem(title: 'Professional deep cleaning'),
    TaskItem(title: 'Fix the leaking tap'),
    TaskItem(title: 'Fertilise and trim plants'),
    TaskItem(title: 'Consult vastu expert for home'),
    TaskItem(title: 'Fix a family photo frame'),
    TaskItem(title: 'Control entry of unwanted pests'),
    TaskItem(title: 'Society mosquito fumigation'),
    TaskItem(title: 'Prepare dinner for a family gathering'),
    TaskItem(title: 'Build custom storage units'),
    TaskItem(title: 'Home preventive maintenance'),
    TaskItem(title: 'Clean grime and stains in Kitchen'),
    TaskItem(title: 'Sanitise and scrub washroom'),
  ];

  int _getVisibleItemCount(Size screenSize) {
    final availableHeight = screenSize.height * 0.75;
    final itemHeight = (screenSize.height * 0.01 * 2) + 50 + 1;
    final maxItems = (availableHeight / itemHeight).floor();
    return maxItems.clamp(3, tasks.length);
  }

  @override
  void initState() {
    super.initState();
    final baseDuration = tasks.length * 300;
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: baseDuration.clamp(2000, 5000)),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final visibleItemCount = _getVisibleItemCount(screenSize);
    final displayItems = _showAllItems ? tasks : tasks.take(visibleItemCount).toList();
    final hasMoreItems = tasks.length > visibleItemCount && !_showAllItems;
    final totalItemsToAnimate = _showAllItems ? tasks.length : visibleItemCount + (hasMoreItems ? 1 : 0);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            verticalSpaceSemiLarge,
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    AppPaths.artboard,
                    width: screenSize.width,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    top: screenSize.height * 0.06,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: screenSize.width * 0.05,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          verticalSpaceMedium,
                          Align(
                            alignment: Alignment.topLeft,
                            child: SvgPicture.asset(
                              SvgPaths.bookMyTask,
                              width: screenSize.width * 0.4,
                            ),
                          ),
                          verticalSpaceSmall,
                          Expanded(
                            child: ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              itemCount: displayItems.length + (hasMoreItems ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index < displayItems.length) {
                                  return AnimatedTaskListItem(
                                    task: displayItems[index],
                                    screenSize: screenSize,
                                    animationController: _animationController,
                                    index: index,
                                    totalItems: totalItemsToAnimate,
                                  );
                                } else if (hasMoreItems) {
                                  return AnimatedMoreText(
                                    animationController: _animationController,
                                    index: visibleItemCount,
                                    totalItems: totalItemsToAnimate,
                                    screenSize: screenSize,
                                    onTap: () {
                                      setState(() {
                                        _showAllItems = true;
                                        final newDuration = tasks.length * 300;
                                        _animationController.duration = Duration(
                                          milliseconds: newDuration.clamp(2000, 5000),
                                        );
                                        _animationController.reset();
                                        _animationController.forward();
                                      });
                                    },
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                              separatorBuilder:
                                  (BuildContext context, int index) {
                                if (index == displayItems.length - 1 && hasMoreItems) {
                                  return const SizedBox.shrink();
                                }
                                return const Divider(
                                  height: 1,
                                );
                              },
                            ),
                          ),
                          Text('Any task, just ask!',
                              style: appTextTheme.titleLarge?.copyWith(fontSize: kIsWeb ? 32 : 32.sp)),
                          SizedBox(height: screenSize.height * 0.02),
                          ElevatedButton(
                              onPressed: () {
                                context.router.push(const LoginRoute());
                              },
                              child: Text(
                                "Get started!",
                                style: appTextTheme.bodyMedium?.copyWith(),
                              )),
                          SizedBox(height: screenSize.height * 0.05),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskItem {
  final String title;

  const TaskItem({required this.title});
}

class AnimatedTaskListItem extends StatelessWidget {
  final TaskItem task;
  final Size screenSize;
  final AnimationController animationController;
  final int index;
  final int totalItems;

  const AnimatedTaskListItem({
    super.key,
    required this.task,
    required this.screenSize,
    required this.animationController,
    required this.index,
    required this.totalItems,
  });

  @override
  Widget build(BuildContext context) {
    final itemDuration = 1.0 / totalItems; // Each item gets equal portion
    final delay = index * itemDuration;
    final end = (index + 1) * itemDuration;
    
    final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Interval(
          delay.clamp(0.0, 1.0),
          end.clamp(0.0, 1.0),
          curve: Curves.easeOut,
        ),
      ),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, -20 * (1 - animation.value)), // Slide from top
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: screenSize.height * 0.01,
              ),
              child: Row(
                children: [
                  SvgPicture.asset(
                    SvgPaths.tickIcon,
                    width: 32,
                    height: 32,
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: Text(
                      task.title,
                      style: appTextTheme.bodySmall
                          ?.copyWith(fontSize: kIsWeb ? 18 : 18.sp, color: AppColors.secondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class AnimatedMoreText extends StatelessWidget {
  final AnimationController animationController;
  final int index;
  final int totalItems;
  final Size screenSize;
  final VoidCallback? onTap;

  const AnimatedMoreText({
    super.key,
    required this.animationController,
    required this.index,
    required this.totalItems,
    required this.screenSize,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Calculate delay for the "more" text (appears after all items)
    final itemDuration = 1.0 / totalItems; // Each item gets equal portion
    final delay = index * itemDuration;
    final end = (index + 1) * itemDuration;
    
    final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Interval(
          delay.clamp(0.0, 1.0),
          end.clamp(0.0, 1.0),
          curve: Curves.easeOut,
        ),
      ),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, -20 * (1 - animation.value)), // Slide from top
            child: Padding(
              padding: EdgeInsets.only(
                top: screenSize.height * 0.015,
                bottom: screenSize.height * 0.015,
                left: 8.0,
                right: 8.0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  GestureDetector(
                    onTap: onTap,
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 8.0,
                      ),
                      child: Text(
                        '...a lot more!',
                        style: appTextTheme.titleSmall?.copyWith(
                          fontSize: kIsWeb ? 18 : 18.sp,
                          color: onTap != null 
                              ? AppColors.primary
                              : null,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screenSize.height * 0.02),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.orangeColor,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
