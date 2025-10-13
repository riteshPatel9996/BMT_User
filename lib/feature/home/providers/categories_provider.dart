import 'package:bookmytask/feature/home/models/category.dart';
import 'package:bookmytask/feature/home/repositories/home_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _defaultIcons = {
  'Cleaning': Icons.cleaning_services,
  'Carpentry': Icons.build,
  'Electrical': Icons.electrical_services,
  'Deep Cleaning': Icons.cleaning_services,
  'Plumbing': Icons.plumbing,
  'Gardner': Icons.yard,
  'Pet Services': Icons.pets,
};


final categoriesProvider = FutureProvider<List<CategoryModel>>((ref) async {
  final repository = ref.watch(homeRepositoryProvider);
  final result = await repository.getCategories();
  return result.fold(
        (failure) => throw Exception(failure.message),
        (categories) => categories.map((category) {
      final fallbackIcon = _defaultIcons[category.name] ?? Icons.category;
      return category.copyWith(fallbackIcon: fallbackIcon);
    }).toList(),
  );
});

final categoryDetailsProvider = FutureProvider.family<CategoryModel, int>((ref, categoryId) async {
  final repository = ref.watch(homeRepositoryProvider);

  final result = await repository.getCategoryDetailsById(categoryId);
  return result.fold(
        (failure) => throw Exception(failure.message),
        (category) {
      final fallbackIcon = _defaultIcons[category.name] ?? Icons.category;
      return category.copyWith(fallbackIcon: fallbackIcon);
    },
  );
});


final getSelectedCategoriesProvider = FutureProvider.family<List<CategoryModel>, List<int>>((ref, categoryIds) async {
  final repository = ref.watch(homeRepositoryProvider);
  final result = await repository.getSelectedCategories(categoryIds);

  return result.fold(
        (failure) => throw Exception('Failed to fetch categories: ${failure.message}'),
        (categories) => categories.map((category) {
      final fallbackIcon = _defaultIcons[category.name] ?? Icons.category;
      return category.copyWith(fallbackIcon: fallbackIcon);
    }).toList(),
  );
});

//// final getSelectedCategoriesProvider = FutureProvider.family<List<CategoryModel>,List<int>>((ref,categoryIds) async {
// //   final repository = ref.watch(homeRepositoryProvider);
// //   final result = await repository.getSelectedCategories(categoryIds);
// //   return result.fold(
// //         (failure) => throw Exception('Failed to fetch categories: ${failure.message}'),
// //         (categories) => categories.map((category) {
// //       final icon = _defaultIcons[category.name] ?? Icons.category;
// //       return category.copyWith(icon: icon);
// //     }).toList(),
// //   );
// // });