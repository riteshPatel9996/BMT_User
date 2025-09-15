import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

class TodayDiscountedServices extends ConsumerWidget {
  const TodayDiscountedServices({super.key, this.isComeFromCart = false});
  final bool isComeFromCart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobileDevice =
        ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Padding(
      padding: EdgeInsets.symmetric(
          horizontal: isMobileDevice
              ? 16
              : isTablet
                  ? 24
                  : 122),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    isComeFromCart
                        ? "Explore today’s discounted tasks"
                        : "Today's discounted tasks",
                    style: appTextTheme.titleLarge?.copyWith(
                      fontSize: isMobileDevice
                          ? 18
                          : isTablet
                              ? 24
                              : 32,
                    ),
                  ),
                ),
              ),
              Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      border: Border.all(color: AppColors.thirdColor),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    'View all',
                    style: appTextTheme.labelMedium?.copyWith(
                        fontFamily: "Ubuntu",
                        color: AppColors.primary,
                        fontSize: isMobileDevice ? 12 : 18),
                  ))
              // OutlinedButton(
              //   style: OutlinedButton.styleFrom(
              //     shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(8),
              //     ),
              //   ),
              //   onPressed: () {},
              //   child: Padding(
              //     padding: EdgeInsets.symmetric(
              //       vertical: isMobileDevice ? 8 : 10,
              //     ),
              //     child: Text(
              //       'View all',
              //       style: appTextTheme.labelMedium?.copyWith(
              //         color: AppColors.primary,
              //         fontSize: isMobileDevice ? 12:18
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
          isMobileDevice ? verticalSpaceMedium : verticalSpaceSemiLarge,
          if (isMobileDevice || isTablet)
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                    children: List.generate(15, (index) {
                  return const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: TaskCard(
                        isMobile: true,
                        isDiscounted: true,
                      ));
                })))
          // SizedBox(
          //   height: 230, // Adjust this height as needed
          //   child: ListView.builder(
          //     scrollDirection: Axis.horizontal,
          //     itemCount: 10,
          //     itemBuilder: (context, index) {
          //       return const Padding(
          //         padding: EdgeInsets.only(right: 16.0),
          //         child: SizedBox(
          //           width: 160, // Adjust this width as needed
          //           child: TaskCard(
          //             isDiscounted: true,
          //           ),
          //         ),
          //       );
          //     },
          //   ),
          // )
          else
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    5,
                    (index) => const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: 16.0, bottom: 16.0),
                        child: TaskCard(isMobile: false, isDiscounted: true),
                      ),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    5,
                    (index) => const Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: 16.0),
                        child: TaskCard(isMobile: false, isDiscounted: true),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
