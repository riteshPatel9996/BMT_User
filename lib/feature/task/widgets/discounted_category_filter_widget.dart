import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:bookmytask/feature/task/providers/selected_discount_category_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class DiscountedTaskCategoryFilterWidget extends ConsumerWidget {
  const DiscountedTaskCategoryFilterWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final selectedDiscountedCategoryId =
        ref.watch(selectedDiscountedCategoryProvider);
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: categories.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text(
            'Error: ${error.toString()}',
            style: const TextStyle(color: Colors.red),
          ),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return const Center(child: Text('No categories found'));
          }
          final allItems = [
            const _AllCategoryItem(),
            ...categories,
          ];

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              if (index == 0) {
                // "All" item
                final isSelected = selectedDiscountedCategoryId == null;
                return _buildFilterChip(
                  'All',
                  isSelected,
                  () {
                    ref
                        .read(selectedDiscountedCategoryProvider.notifier)
                        .state = null;
                  },
                  Icons.clear_all,
                  null,
                );
              } else {
                // Regular category items
                final category = categories[index - 1];
                final isSelected = selectedDiscountedCategoryId == category.id;
                return _buildFilterChip(
                  category.name,
                  isSelected,
                  () {
                    ref
                        .read(selectedDiscountedCategoryProvider.notifier)
                        .state = category.id;
                  },
                  null,
                  category.iconSvg ?? '',
                );
              }
            },
            separatorBuilder: (context, index) => horizontalSpaceSmall,
            itemCount: allItems.length,
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap,
      IconData? icon, String? iconSvg) {
    return FilterChip(
      label: Row(
        children: [
          iconSvg != null
              ? SvgPicture.string(
                  iconSvg,
                  height: 16,
                  width: 16,
                  colorFilter: ColorFilter.mode(
                    isSelected ? Colors.white : AppColors.greyColor2,
                    BlendMode.srcIn,
                  ),
                )
              : Icon(
                  icon,
                  size: 16,
                  color: isSelected ? Colors.white : AppColors.greyColor2,
                ),
          horizontalSpaceSmall,
          Text(
            label,
            style: appTextTheme.headlineSmall?.copyWith(
              color: isSelected ? Colors.white : AppColors.greyColor2,
            ),
          ),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.white,
      selectedColor: AppColors.greyColor2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(
          color: AppColors.greyColor2,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      showCheckmark: false,
    );
  }
}

class _AllCategoryItem {
  const _AllCategoryItem();
}
