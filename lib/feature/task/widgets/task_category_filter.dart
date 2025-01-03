import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/screens/task_category_screen.dart';
import 'package:flutter/material.dart';

class TaskCategoryFilterWidget extends StatefulWidget {
  const TaskCategoryFilterWidget({super.key});

  @override
  State<TaskCategoryFilterWidget> createState() =>
      _TaskCategoryFilterWidgetState();
}

class _TaskCategoryFilterWidgetState extends State<TaskCategoryFilterWidget> {
  final List<FilterCategory> categories = const [
    FilterCategory(
        label: 'Best Seller', isSelected: true, icon: Icons.bookmark),
    FilterCategory(label: 'Small Tasks', isSelected: false, icon: Icons.check),
    FilterCategory(label: 'Big Tasks', isSelected: false, icon: Icons.done_all),
    FilterCategory(
        label: 'Best Offers', isSelected: false, icon: Icons.percent),
  ];

  void _onFilterSelected(int index) {
    setState(() {
      for (var i = 0; i < categories.length; i++) {
        categories[i] = categories[i].copyWith(isSelected: i == index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          return _buildFilterChip(
            categories[index],
            () => _onFilterSelected(index),
            categories[index].icon,
          );
        },
        separatorBuilder: (context, index) => horizontalSpaceSmall,
        itemCount: categories.length,
      ),
    );
  }

  Widget _buildFilterChip(
      FilterCategory category, VoidCallback onTap, IconData icon) {
    return FilterChip(
      label: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: category.isSelected ? Colors.white : AppColors.greyColor2,
          ),
          horizontalSpaceSmall,
          Text(
            category.label,
            style: appTextTheme.headlineSmall?.copyWith(
              color: category.isSelected ? Colors.white : AppColors.greyColor2,
            ),
          ),
        ],
      ),
      selected: category.isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.white,
      selectedColor: AppColors.greyColor2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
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
