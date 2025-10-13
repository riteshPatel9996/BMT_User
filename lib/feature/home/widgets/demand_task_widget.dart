import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/widgets/task_card.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/material.dart';

class DemandTaskWidget extends StatelessWidget {
  DemandTaskWidget({super.key, required this.services});
  final List<ServiceModel> services;

  void _navigateToTaskCategory(BuildContext context, ServiceModel service) {
    if (service.id == null) {
      return;
    }

    final categoryIds = service.categoryIds;
    final categoryId = (categoryIds != null && categoryIds.isNotEmpty) 
        ? categoryIds.first 
        : 1; // Default category ID

    context.router.push(TaskCategoriesRoute(
      categoryId: categoryId,
      serviceId: service.id,
    ));
  }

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
            SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                    children: List.generate(services.length, (index) {
                  return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: GestureDetector(
                        onTap: () => _navigateToTaskCategory(context, services[index]),
                        child: TaskCard(
                          isMobile: true,
                          isDiscounted: true,
                          service: ServiceModel(
                            id: services[index].id,
                            name: services[index].name ?? '',
                            description: services[index].description ?? '',
                            price: services[index].price ?? 0,
                            imageUrl: services[index].imageUrl,
                            categoryIds: services[index].categoryIds,
                          ),
                        ),
                      ));
                })))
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
              itemCount: services.length,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _navigateToTaskCategory(context, services[index]),
                  child: TaskCard(
                    isMobile: false,
                    isDiscounted: true,
                    service: services[index],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
