import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:flutter/material.dart';

class DemandTaskWidget extends StatelessWidget {
  const DemandTaskWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 600;

    // Calculate number of columns based on screen width
    int crossAxisCount;
    double horizontalPadding;

    if (screenWidth > 1200) {
      crossAxisCount = 5;
      horizontalPadding = screenWidth * 0.1;
    } else if (screenWidth > 900) {
      crossAxisCount = 4;
      horizontalPadding = screenWidth * 0.08;
    } else if (screenWidth > 600) {
      crossAxisCount = 3;
      horizontalPadding = screenWidth * 0.06;
    } else {
      crossAxisCount = 2;
      horizontalPadding = screenWidth * 0.04;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Task in demand",
                      style: appTextTheme.titleLarge
                          ?.copyWith(fontSize: isMobile ? 18 : null),
                    ),
                  ),
                ),
              ],
            ),
          ),
          verticalSpaceSmall,
          if (isMobile)
            SizedBox(
              height: 235, // Adjust this height as needed
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 10,
                itemBuilder: (context, index) {
                  return const Padding(
                    padding: EdgeInsets.only(right: 16.0),
                    child: SizedBox(
                      width: 160, // Adjust this width as needed

                      child: TaskCard(
                        isMobile: true,
                        isDiscounted: true,
                      ),
                    ),
                  );
                },
              ),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                childAspectRatio: 0.8,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: 10,
              itemBuilder: (context, index) {
                return const TaskCard(
                  isMobile: false,
                  isDiscounted: true,
                );
              },
            ),
        ],
      ),
    );
  }
}
