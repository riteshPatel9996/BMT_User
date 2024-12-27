import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

@RoutePage()
class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  final List<TaskItem> tasks = const [
    TaskItem(icon: SvgPaths.vacuum, title: 'Home cleaning'),
    TaskItem(icon: SvgPaths.skillet, title: 'Prepare dinner for the guests'),
    TaskItem(icon: SvgPaths.plumbing, title: 'Fix the leaking tap'),
    TaskItem(icon: SvgPaths.fertilise, title: 'Fertilise and trim the plants'),
    TaskItem(icon: SvgPaths.deepClean, title: 'Deep clean the car'),
    TaskItem(icon: SvgPaths.explore, title: 'Consult vastu expert for home'),
    TaskItem(icon: SvgPaths.explore, title: 'Consult vastu expert for home'),
    TaskItem(icon: SvgPaths.explore, title: 'Consult vastu expert for home'),
    TaskItem(icon: SvgPaths.explore, title: 'Consult vastu expert for home'),
  ];

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;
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
                          Align(
                            alignment: Alignment.topLeft,
                            child: SvgPicture.asset(
                              SvgPaths.bookMyTask,
                              width: screenSize.width * 0.4,
                            ),
                          ),
                          Expanded(
                            child: ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              itemCount: tasks.length + 1,
                              itemBuilder: (context, index) {
                                if (index < tasks.length) {
                                  return TaskListItem(
                                    task: tasks[index],
                                    screenSize: screenSize,
                                  );
                                } else {
                                  return Column(
                                    children: [
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(
                                            vertical: screenSize.height * 0.01,
                                          ),
                                          child: Text('...a lot more!',
                                              style: appTextTheme.titleSmall
                                                  ?.copyWith(fontSize: 18)),
                                        ),
                                      ),
                                      verticalSpaceRegular,
                                      const Divider(
                                        height: 1,
                                        thickness: 1,
                                        color: AppColors.orangeColor,
                                      ),
                                    ],
                                  );
                                }
                              },
                              separatorBuilder:
                                  (BuildContext context, int index) {
                                return const Divider(
                                  height: 1,
                                );
                              },
                            ),
                          ),
                          Text('Any task, just ask!',
                              style: appTextTheme.titleLarge),
                          SizedBox(height: screenSize.height * 0.02),
                          ElevatedButton(
                              onPressed: () {
                                context.router.push(LoginRoute());
                              },
                              child: Text(
                                "Get started!",
                                style: appTextTheme.bodyMedium,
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
  final String icon;
  final String title;

  const TaskItem({required this.icon, required this.title});
}

class TaskListItem extends StatelessWidget {
  final TaskItem task;
  final Size screenSize;

  const TaskListItem({
    super.key,
    required this.task,
    required this.screenSize,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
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
          SvgPicture.asset(
            task.icon,
            width: screenSize.width * 0.06,
          ),
          Expanded(
            child: Text(
              task.title,
              style: appTextTheme.bodySmall
                  ?.copyWith(fontSize: 18, color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }
}
