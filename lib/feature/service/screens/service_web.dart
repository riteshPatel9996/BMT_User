import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/web_footer_section.dart';
import 'package:bookmytask/feature/profile/screens/web_profile_card/widgets/profile_sub_header_widget.dart';
import 'package:bookmytask/feature/task/screens/task_category_screen.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../web_widgets/service_body.dart';
import '../../home/widgets/top_nav_bar_web.dart';

@RoutePage()
class ServiceWebPage extends StatelessWidget {
  const ServiceWebPage(
      {super.key,
      @PathParam('categoryName') required this.categoryName,
      @PathParam('categoryId') required this.categoryId,
      @PathParam('isComeFromDiscountedServices')
      required this.isComeFromDiscountedServices});

  final int categoryId;
  final String categoryName;
  final bool isComeFromDiscountedServices;

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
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
                              categoryName: categoryName,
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
              categoryName: categoryName,
              categoryId: categoryId,
              tagIdToPass: null,
              isComeFromDiscountedServices: false,
              isComeFromHappyHourServices: false,
            ));
  }
}
