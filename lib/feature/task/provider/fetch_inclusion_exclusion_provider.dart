import 'package:bookmytask/feature/task/models/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final inclusionExclusionProvider =
    FutureProvider<List<InclusionExclusionModel>>((ref) async {
  final result =
      await ref.watch(taskRepositoryProvider).fetchInclusionExclusionList();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});
