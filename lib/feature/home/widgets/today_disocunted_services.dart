import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/discounted_services_provider.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:bookmytask/feature/task/providers/selected_happy_hour_category_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';

import '../../task/providers/selected_happy_hour_category_provider.dart';

class TodayDiscountedServices extends ConsumerWidget {
  const TodayDiscountedServices({super.key, this.isComeFromCart = false});
  final bool isComeFromCart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobileDevice =
        ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    final discountService = ref.watch(discountedOfferingsServicesProvider(
        const DiscountedOfferingsParams(
            categoryId: null, includeFreeDiscounts: true, limit: 11)));

    return discountService.when(
      data: (services) {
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
                  GestureDetector(
                    onTap: () {
                      ref
                          .read(selectedDiscountedCategoryProvider.notifier)
                          .state = null;
                      ref
                          .read(selectedHappyHourCategoryProvider.notifier)
                          .state = null;
                      context.router.push(TaskCategoriesRoute(
                          categoryId: 0,
                          categoryName: "Today's Discounted tasks",
                          isComeFromDiscountedServices: true));
                    },
                    child: Container(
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
                        )),
                  )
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
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(services?.length ?? 0, (index) {
                      return Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: TaskCard(
                            isMobile: true,
                            isDiscounted: true,
                            service: services?[index],
                          ));
                    }),
                  ),
                )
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
                    // First row - first 5 items
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(
                        (services?.length ?? 0) > 5
                            ? 5
                            : (services?.length ?? 0),
                        (index) => Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                                right: 16.0, bottom: 16.0),
                            child: TaskCard(
                                isMobile: false,
                                isDiscounted: true,
                                service: services?[index]),
                          ),
                        ),
                      ),
                    ),
                    // Second row - next 5 items (items 5-9, limited to 5)
                    if ((services?.length ?? 0) > 5)
                      Row(
                        children: List.generate(
                          (services?.length ?? 0) > 10
                              ? 5
                              : ((services?.length ?? 0) - 5),
                          (index) => Padding(
                            padding: const EdgeInsets.only(right: 16.0),
                            child: TaskCard(
                                width: 226,
                                isMobile: false,
                                isDiscounted: true,
                                service: services?[index + 5]),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (error, stack) => const SizedBox.shrink(),
    );
  }
}
