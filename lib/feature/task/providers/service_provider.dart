import 'package:bookmytask/feature/home/providers/selected_category_provider.dart';
import 'package:bookmytask/feature/task/models/offering_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/providers/tags_provider.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// final servicesProvider = FutureProvider<List<ServiceModel>>((ref) async {
//   final repository = ref.watch(taskRepositoryProvider);
//   final selectedCategory = ref.watch(selectedCategoryProvider);
//   final int? selectedTag = ref.watch(selectedTagProvider);
//
//   if (selectedCategory == null) {
//     return [];
//   }
//
//   final categoryId = selectedCategory;
//
//   if (selectedTag == null || selectedTag == allTagId) {
//     final result = await repository.getServices(categoryId);
//     return result.fold(
//           (failure) => throw Exception(failure.message),
//           (services) => services,
//     );
//   }
//
//   final int tagId = selectedTag;
//   final result = await repository.getServicesByTag(categoryId, tagId);
//   return result.fold(
//         (failure) => throw Exception(failure.message),
//         (services) => services,
//   );
// });

final fetchServicesAndPackageProvider = FutureProvider.family
    .autoDispose<List<ServiceModel>, ({int categoryId, int? tagId})>(
        (ref, params) async {
  final repository = ref.watch(taskRepositoryProvider);
  final result = await repository.getServicesAndPackagesApi(
    categoryId: params.categoryId,
    tagId: params.tagId,
  );
  return result.fold(
    (failure) => throw Exception(failure.message),
    (services) {
      print('Total services and packages fetched: ${services.length}');
      for (var service in services) {
        print(
            'Service/Package: ${service.name}, Type: ${service.type}, ID: ${service.id}');
      }
      return services;
    },
  );
});

// Replace global loading state with service-specific loading state
final serviceLoadingProvider =
    StateNotifierProvider<ServiceLoadingNotifier, Map<int, bool>>((ref) {
  return ServiceLoadingNotifier();
});

class ServiceLoadingNotifier extends StateNotifier<Map<int, bool>> {
  ServiceLoadingNotifier() : super({});

  void setLoading(int serviceId, bool isLoading) {
    final newState = Map<int, bool>.from(state);
    newState[serviceId] = isLoading;
    state = newState;
  }

  bool isServiceLoading(int serviceId) {
    return state[serviceId] ?? false;
  }
}
