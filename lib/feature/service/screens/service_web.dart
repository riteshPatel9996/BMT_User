import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/task/screens/task_category_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../web_widgets/service_body.dart';
import '../../home/widgets/top_nav_bar_web.dart';
import '../../home/providers/categories_provider.dart';

@RoutePage()
class ServiceWebPage extends ConsumerWidget {
  const ServiceWebPage(
      {super.key,
      @PathParam('categoryId') required this.categoryId,
      @PathParam('isComeFromDiscountedServices')
      required this.isComeFromDiscountedServices});

  final int categoryId;
  final bool isComeFromDiscountedServices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final categoryDetails = ref.watch(categoryDetailsProvider(categoryId));
    
    return categoryDetails.when(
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
                                ServiceBodyWeb(
                                  categoryName: category.name,
                                  categoryId: categoryId,
                                  isComeFromDiscountedServices:
                                      isComeFromDiscountedServices,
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
                  isComeFromDiscountedServices: false,
                  isComeFromHappyHourServices: false,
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
