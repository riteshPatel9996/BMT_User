import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/tags_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskCategoryFilterWidget extends ConsumerWidget {
  const TaskCategoryFilterWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsProvider);
    final selectedTagId = ref.watch(selectedTagProvider);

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
      child: tagsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(
          child: Text(
            'Error: ${error.toString()}',
            style: const TextStyle(color: Colors.red),
          ),
        ),
        data: (tags) {
          if (tags.isEmpty) {
            return const Center(child: Text('No tags found'));
          }

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            itemBuilder: (context, index) {
              final tag = tags[index];
              final isSelected = selectedTagId == tag.id;
              return _buildFilterChip(
                tag.name,
                isSelected,
                () => ref.read(selectedTagProvider.notifier).state = tag.id,
                tag.icon ?? Icons.local_offer,
              );
            },
            separatorBuilder: (context, index) => horizontalSpaceSmall,
            itemCount: tags.length,
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(
      String label, bool isSelected, VoidCallback onTap, IconData icon) {
    return FilterChip(
      label: Row(
        children: [
          Icon(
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

