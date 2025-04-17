import 'package:bookmytask/feature/task/models/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final inclusionExclusionProvider =
    FutureProvider.family<List<InclusionExclusionModel>,int>((ref,serviceId) async {
  final result =
      await ref.watch(taskRepositoryProvider).fetchInclusionExclusionList(serviceId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});
