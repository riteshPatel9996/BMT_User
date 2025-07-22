import 'package:bookmytask/feature/home/repositories/home_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final searchProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, searchQuery) async {
  if (searchQuery.isEmpty) return [];

  final repository = ref.watch(homeRepositoryProvider);
  final result = await repository.searchApi(searchTerm: searchQuery);

  return result.fold(
        (failure) => [],
        (searchResults) => searchResults,
  );
});


// Provider to store selected service/package for search results
final selectedSearchResultProvider = StateProvider<Map<String, dynamic>?>((ref) => null);