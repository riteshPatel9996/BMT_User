import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:bookmytask/feature/home/providers/selected_category_provider.dart';
import 'package:bookmytask/feature/home/widgets/service_item_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AnotherServicesListings extends ConsumerWidget {
  const AnotherServicesListings({super.key, required this.width});
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    final horizontalPadding = width * 0.1;
    final ScrollController scrollController = ScrollController();
    final bool isMobile = MediaQuery.of(context).size.width < 600;

    return Padding(
      padding:
          EdgeInsets.symmetric(horizontal: isMobile ? 0 : horizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          verticalSpaceMedium,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('Looking for something else?',
                style: appTextTheme.titleMedium),
          ),
          verticalSpaceMedium,
          categoriesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => Center(
              child: Text('Error: ${error.toString()}'),
            ),
            data: (categories) {
              if (categories.isEmpty) {
                return const Center(child: Text('No categories found'));
              }

              return SizedBox(
                height: 130,
                child: ListView.separated(
                  controller: scrollController,
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final selectedCategory = ref.read(selectedCategoryProvider);
                    if (categories[index].id == selectedCategory) {
                      return const SizedBox();
                    }
                    return GestureDetector(
                      onTap: () {
                        ref.read(selectedCategoryProvider.notifier).state =
                            categories[index].id;
                        context.router.replace(TaskCategoriesRoute(
                            categoryId: categories[index].id));
                      },
                      child: ServiceItemCard(
                          category: categories[index],
                          first: index == 0,
                          last: index == categories.length - 1),
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return horizontalSpaceSmall;
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
