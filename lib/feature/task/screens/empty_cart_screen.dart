import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:bookmytask/feature/home/widgets/app_promotion.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:bookmytask/feature/home/widgets/today_disocunted_services.dart';
import 'package:bookmytask/feature/home/widgets/top_nav_bar_web.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:bookmytask/feature/task/providers/selected_happy_hour_category_provider.dart';
import 'package:bookmytask/feature/task/screens/task_category_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class EmptyCartScreen extends ConsumerWidget {
  const EmptyCartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: kIsWeb
            ? Column(
                children: [
                  const TopNavBarWeb(),
                  verticalSpaceMediumLarge,
                  const ProfileSubHeaderCommon(),
                  verticalSpaceMediumLarge,
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 121),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          SvgPicture.asset(
                                              SvgPaths.bmtassurance),
                                          verticalSpaceSmall,
                                          Center(
                                              child: Text('Good job!',
                                                  style: appTextTheme.titleLarge
                                                      ?.copyWith(
                                                          fontSize: 48))),
                                          verticalSpaceMedium,
                                          Text(
                                              'Looks like all you’ve \n completed all your tasks!',
                                              textAlign: TextAlign.center,
                                              style: appTextTheme.bodyMedium
                                                  ?.copyWith(
                                                      color:
                                                          AppColors.secondary)),
                                          verticalSpaceMedium,
                                          SymmetricPadding(
                                            child: ElevatedButton(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      AppColors.primary,
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 16,
                                                    vertical: 16,
                                                  ),
                                                ),
                                                onPressed: () {
                                                  ref
                                                      .read(
                                                          selectedDiscountedCategoryProvider
                                                              .notifier)
                                                      .state = null;
                                                  ref
                                                      .read(
                                                          selectedHappyHourCategoryProvider
                                                              .notifier)
                                                      .state = null;
                                                  context.router.push(
                                                      TaskCategoriesRoute(
                                                          categoryId: 0,
                                                          categoryName:
                                                              "Today's Discounted tasks",
                                                          isComeFromDiscountedServices:
                                                              true));
                                                },
                                                child: Text(
                                                  'Explore happy hour deals',
                                                  style:
                                                      appTextTheme.bodyMedium,
                                                )),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        padding: const EdgeInsets.only(
                                            left: 16, right: 16, top: 16),
                                        decoration: BoxDecoration(
                                          color: const Color(0XFFF2F2F2),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              "Tasks often booked together",
                                              style: appTextTheme.bodyMedium
                                                  ?.copyWith(
                                                      fontSize: 24,
                                                      color: AppColors.primary),
                                            ),
                                            verticalSpaceMedium,
                                            SizedBox(
                                              height: 217,
                                              child: ListView.builder(
                                                physics:
                                                    const BouncingScrollPhysics(),
                                                scrollDirection:
                                                    Axis.horizontal,
                                                itemCount: 10,
                                                itemBuilder: (context, index) {
                                                  return const Padding(
                                                    padding: EdgeInsets.only(
                                                        right: kIsWeb ? 8 : 16),
                                                    child: SizedBox(
                                                      width: 160,
                                                      child: TaskCard(
                                                        isMobile: kIsWeb
                                                            ? false
                                                            : true,
                                                        addIcon: true,
                                                        isDiscounted: false,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          verticalSpaceLarge,
                          const AppPromotion(),
                          verticalSpaceLarge100,
                          const WebFooterSection()
                        ],
                      ),
                    ),
                  )
                ],
              )
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TaskCategoryAppBar("Your task list", false,
                              comeFromCart: true),
                          verticalSpaceLargest,
                          SvgPicture.asset(SvgPaths.bmtassurance),
                          verticalSpaceRegular,
                          Center(
                              child: Text('Good job!',
                                  style: appTextTheme.titleLarge
                                      ?.copyWith(fontSize: 48))),
                          verticalSpaceRegular,
                          Text(
                              'Looks like all you’ve \n completed all your tasks!',
                              textAlign: TextAlign.center,
                              style: appTextTheme.bodyMedium
                                  ?.copyWith(color: AppColors.secondary)),
                          verticalSpaceLargest,
                          const TodayDiscountedServices(
                            isComeFromCart: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SymmetricPadding(
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                          onPressed: () {
                            ref
                                .read(
                                    selectedHappyHourCategoryProvider.notifier)
                                .state = null;
                            ref
                                .read(
                                    selectedDiscountedCategoryProvider.notifier)
                                .state = null;
                            context.router.push(TaskCategoriesRoute(
                                categoryId: 0,
                                categoryName: "Happy Hour deals",
                                isComeFromHappyHourServices: true));
                          },
                          child: Text(
                            'Explore happy hour deals',
                            style: appTextTheme.bodyMedium,
                          )),
                    ),
                  ),
                  verticalSpaceSemiLarge
                ],
              ),
      ),
    );
  }

  Widget header(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16),
      child: Row(
        children: [
          InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: const Icon(
                Icons.keyboard_arrow_left,
                color: AppColors.secondary,
              )),
          horizontalSpaceTiny,
          Text(
            "Your task list",
            style: appTextTheme.titleSmall,
          ),
          const Spacer(),
          InkWell(
            onTap: () {
              context.router.push(BottomNavBarRoute(currentIndex: 2));
            },
            child: const Icon(
              Icons.person_outline_outlined,
              color: Color.fromARGB(255, 0, 0, 0),
            ),
          )
        ],
      ),
    );
  }
}
