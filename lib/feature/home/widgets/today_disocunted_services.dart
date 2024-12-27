import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TodayDiscountedServices extends ConsumerWidget {
  const TodayDiscountedServices({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileDevice = ref.watch(checkDeviceProvider);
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
                      "Today's discounted tasks",
                      style: appTextTheme.titleLarge?.copyWith(
                        fontSize: isMobile ? 20 : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16), // Add some spacing
                OutlinedButton(
                  onPressed: () {},
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: isMobileDevice ? 8 : 10,
                    ),
                    child: Text(
                      'View all',
                      style: appTextTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          verticalSpaceRegular,
          if (isMobile)
            SizedBox(
              height: 280, // Adjust this height as needed
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 10,
                itemBuilder: (context, index) {
                  return const Padding(
                    padding: EdgeInsets.only(right: 16.0),
                    child: SizedBox(
                      width: 200, // Adjust this width as needed
                      child: TaskCard(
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
                  isDiscounted: true,
                );
              },
            ),
        ],
      ),
    );
  }
}
