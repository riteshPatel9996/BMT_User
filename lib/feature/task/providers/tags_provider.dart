import 'package:bookmytask/feature/task/models/tag.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _defaultIcons = {
  'All': Icons.clear_all,
  'Best Seller': Icons.bookmarks_rounded,
  'Small Tasks': Icons.check,
  'Big Tasks': Icons.done_all,
  'Best Offers': Icons.percent,
};

const int allTagId = -999;

final tagsProvider = FutureProvider<List<TagModel>>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  final result = await repository.getTags();

  return result.fold(
        (failure) => throw Exception(failure.message),
        (tags) {
      final allTag = TagModel(
        id: allTagId,
        name: 'All',
        description: 'Show all items',
        createdAt: DateTime.now(),
        softDelete: false,
        icon: Icons.all_inclusive,
      );

      final tagsWithAll = [allTag, ...tags];

      return tagsWithAll.map((tag) {
        final icon = _defaultIcons[tag.name] ?? Icons.local_offer;
        return tag.copyWith(icon: icon);
      }).toList();
    },
  );
});

final selectedTagProvider = StateProvider<int?>((ref) => allTagId);