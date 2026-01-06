import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:bookmytask/feature/service/web_widgets/category_filter_widget.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiscountCategoryFilterWeb extends ConsumerWidget {
  const DiscountCategoryFilterWeb({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final selectedDiscountedCategoryId =
        ref.watch(selectedDiscountedCategoryProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: categoriesAsync.when(
        loading: () => const CircularProgressIndicator(),
        error: (error, stackTrace) => Text('Error: ${error.toString()}'),
        data: (tags) {
          // Create list with "All" option first, then categories
          final allItems = [
            null, // Represents "All" option
            ...tags,
          ];

          return SizedBox(
            height: MediaQuery.of(context).size.height * 0.85,
            child: SingleChildScrollView(
              child: Column(
                children: allItems.map((item) {
              final index = allItems.indexOf(item);

              if (item == null) {
                // "All" option
                return Column(
                  children: [
                    CategoryFilterWidget(
                      icon: Icons.clear_all,
                      text: 'All',
                      tagId: null,
                      isSelected: selectedDiscountedCategoryId == null,
                      onTap: () {
                        ref
                            .read(selectedDiscountedCategoryProvider.notifier)
                            .state = null;
                        ref
                            .read(
                                selectedDiscountedCategoryIconAndName.notifier)
                            .state = {
                          'icon':  Icons.clear_all,
                          'name': "All",
                        };
                      },
                    ),
                    if (index < allItems.length - 1) verticalSpaceMedium,
                  ],
                );
              } else {
                // Regular category items
                return Column(
                  children: [
                    CategoryFilterWidget(
                      iconSvg: item.iconSvg,
                      text: item.name,
                      tagId: item.id,
                      isSelected: item.id == selectedDiscountedCategoryId,
                      onTap: () {
                        ref.read(selectedDiscountedCategoryProvider.notifier) .state = item.id;
                        ref.read(selectedDiscountedCategoryIconAndName.notifier)
                            .state = {
                          'icon': item.iconSvg,
                          'name': item.name,
                        };
                      },
                    ),
                    if (index < allItems.length - 1) verticalSpaceMedium,
                  ],
                );
              }
            }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}
