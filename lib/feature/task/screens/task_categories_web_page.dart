import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/task/screens/task_category_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../service/web_widgets/service_body.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/providers/categories_provider.dart';

@RoutePage()
class TaskCategoriesWebPage extends ConsumerWidget {
  const TaskCategoriesWebPage(
      {@PathParam('categoryId') required this.categoryId,
      this.isComeFromDiscountedServices = false,
      this.isComeFromHappyHourServices = false,
      this.serviceId,
      super.key});
  final int categoryId;
  final bool isComeFromDiscountedServices;
  final bool isComeFromHappyHourServices;
  final int? serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);

    // For discounted/happy hour services (categoryId = 0), we don't need to fetch category details
    final shouldFetchCategory = categoryId != 0;
    final categoryDetails = shouldFetchCategory
        ? ref.watch(categoryDetailsProvider(categoryId))
        : null;

    // For categoryId = 0, render directly without waiting for category details
    if (!shouldFetchCategory) {
      return isDesktop
          ? Scaffold(
              backgroundColor: Colors.white,
              body: LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    children: [
                      const TopNavBarWeb(),
                      verticalSpaceMediumLarge,
                      const ProfileSubHeaderCommon(),
                      verticalSpaceMediumLarge,
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TaskCategoriesWebBodyPage(
                                categoryId: categoryId,
                                isComeFromDiscountedServices:
                                    isComeFromDiscountedServices,
                                isComeFromHappyHourServices:
                                    isComeFromHappyHourServices,
                                serviceId: serviceId,
                              ),
                              const WebFooterSection()
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            )
          : Scaffold(
              backgroundColor: Colors.white,
              body: ServicesListWidget(
                categoryId: categoryId,
                tagIdToPass: null,
                isComeFromDiscountedServices: isComeFromDiscountedServices,
                isComeFromHappyHourServices: isComeFromHappyHourServices,
                serviceId: serviceId,
              ));
    }

    // For regular categories, use the existing logic
    return categoryDetails!.when(
      data: (category) {
        return isDesktop
            ? Scaffold(
                backgroundColor: Colors.white,
                body: LayoutBuilder(
                  builder: (context, constraints) {
                    return Column(
                      children: [
                        const TopNavBarWeb(),
                        verticalSpaceMediumLarge,
                        const ProfileSubHeaderCommon(),
                        verticalSpaceMediumLarge,
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                TaskCategoriesWebBodyPage(
                                  categoryId: categoryId,
                                  isComeFromDiscountedServices:
                                      isComeFromDiscountedServices,
                                  isComeFromHappyHourServices:
                                      isComeFromHappyHourServices,
                                  serviceId: serviceId,
                                ),
                                const WebFooterSection()
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              )
            : Scaffold(
                backgroundColor: Colors.white,
                body: ServicesListWidget(
                  categoryId: categoryId,
                  tagIdToPass: null,
                  isComeFromDiscountedServices: isComeFromDiscountedServices,
                  isComeFromHappyHourServices: isComeFromHappyHourServices,
                  serviceId: serviceId,
                ));
      },
      loading: () => const Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        backgroundColor: Colors.white,
        body: Center(
          child: Text('Error loading category: $error'),
        ),
      ),
    );
  }
}
