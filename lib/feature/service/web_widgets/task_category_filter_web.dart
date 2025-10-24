import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/service/web_widgets/category_filter_widget.dart';
import 'package:bookmytask/feature/task/providers/tags_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TaskCategoryFilterWeb extends ConsumerWidget {
  const TaskCategoryFilterWeb({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tagsAsync = ref.watch(tagsProvider);
    final selectedTagId = ref.watch(selectedTagProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: tagsAsync.when(
        loading: () => const CircularProgressIndicator(),
        error: (error, stackTrace) => Text('Error: ${error.toString()}'),
        data: (tags) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.85,
          child: SingleChildScrollView(
            child: Column(
              children: tags.map((tag) {
                final index = tags.indexOf(tag);
                return Column(
                  children: [
                    CategoryFilterWidget(
                      text: tag.name,
                      tagId: tag.id,
                      isSelected: tag.id == selectedTagId,
                      onTap: () {
                        ref.read(selectedTagProvider.notifier).state = tag.id;
                      },
                      icon: tag.icon ?? Icons.local_offer,
                    ),
                    if (index < tags.length - 1) verticalSpaceMedium,
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}