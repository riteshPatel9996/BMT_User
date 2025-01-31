import 'package:bookmytask/feature/task/screens/your_task_list.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class AddTaskModelSheet extends StatelessWidget {
  const AddTaskModelSheet({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              AddTaskDetails(),
            ],
          );
        },
      ),
    );
  }
}

class AddTaskDetails extends StatefulWidget {
  const AddTaskDetails({super.key});

  @override
  State<AddTaskDetails> createState() => _AddTaskDetailsState();
}

class _AddTaskDetailsState extends State<AddTaskDetails> {
  bool _isClicked = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Electrical Service", style: appTextTheme.titleMedium),
                    verticalSpaceMedium,
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F2F2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Prebook and save 30%",
                              style: appTextTheme.titleMedium),
                          verticalSpaceSmall,
                          Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.white,
                                border: Border.all(
                                    width: 1, color: const Color(0xffCACACA))),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16.0, horizontal: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Spares Procurement",
                                            style: appTextTheme.titleSmall,
                                          ),
                                          horizontalSpaceTiny,
                                          const Icon(
                                            Icons.info_outline,
                                            color: AppColors.secondary,
                                            size: 16,
                                          )
                                        ],
                                      ),
                                      verticalSpaceRegular,
                                      Row(
                                        children: [
                                          Text(
                                            "₹150",
                                            style: appTextTheme.headlineSmall
                                                ?.copyWith(
                                              decoration:
                                                  TextDecoration.lineThrough,
                                              color: AppColors.secondary,
                                            ),
                                          ),
                                          horizontalSpaceSmall,
                                          Text(
                                            "₹120",
                                            style: appTextTheme.headlineSmall
                                                ?.copyWith(
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  InkWell(
                                      onTap: () {
                                        setState(() {
                                          _isClicked = !_isClicked;
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: _isClicked ? 8 : 16,
                                            vertical: 16),
                                        decoration: _isClicked
                                            ? BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                gradient: const LinearGradient(
                                                    colors: [
                                                      Color(0xffFFEA75),
                                                      Color(0xffBD7611),
                                                    ]),
                                              )
                                            : BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                color: AppColors.secondary,
                                              ),
                                        child: Text(
                                          _isClicked
                                              ? "Free for you!"
                                              : "Add to list",
                                          style: appTextTheme.headlineSmall
                                              ?.copyWith(
                                                  color: _isClicked
                                                      ? AppColors.primary
                                                      : Colors.white),
                                        ),
                                      )),
                                ],
                              ),
                            ),
                          ),
                          verticalSpaceSmall,
                          Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.white,
                                border: Border.all(
                                    width: 1, color: const Color(0xffCACACA))),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 16.0, horizontal: 16),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Spares Procurement",
                                            style: appTextTheme.titleSmall,
                                          ),
                                          horizontalSpaceTiny,
                                          const Icon(
                                            Icons.info_outline,
                                            color: AppColors.secondary,
                                            size: 16,
                                          )
                                        ],
                                      ),
                                      verticalSpaceRegular,
                                      Row(
                                        children: [
                                          Text(
                                            "₹150",
                                            style: appTextTheme.headlineSmall
                                                ?.copyWith(
                                              decoration:
                                                  TextDecoration.lineThrough,
                                              color: AppColors.secondary,
                                            ),
                                          ),
                                          horizontalSpaceSmall,
                                          Text(
                                            "₹120",
                                            style: appTextTheme.headlineSmall
                                                ?.copyWith(
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  InkWell(
                                      onTap: () {
                                        setState(() {
                                          _isClicked = !_isClicked;
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: _isClicked ? 8 : 16,
                                            vertical: 16),
                                        decoration: _isClicked
                                            ? BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                gradient: const LinearGradient(
                                                    colors: [
                                                      Color(0xffFFEA75),
                                                      Color(0xffBD7611),
                                                    ]),
                                              )
                                            : BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                color: AppColors.secondary,
                                              ),
                                        child: Text(
                                          _isClicked
                                              ? "Free for you!"
                                              : "Add to list",
                                          style: appTextTheme.headlineSmall
                                              ?.copyWith(
                                                  color: _isClicked
                                                      ? AppColors.primary
                                                      : Colors.white),
                                        ),
                                      )),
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
            ),
          ),
          // Bottom Add Task Button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context)=> YourTaskList()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "Add task",
                  style:
                      appTextTheme.bodyMedium?.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
