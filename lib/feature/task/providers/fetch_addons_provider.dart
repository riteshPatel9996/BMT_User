import 'package:bookmytask/feature/task/models/addons_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final addOnsProvider =
    FutureProvider.family<List<AddOnModel>, int>((ref, serviceId) async {
  final result = await ref.watch(taskRepositoryProvider).fetchAddons(
        serviceId,
      );
  return result.fold(
    (failure) {
      throw Exception(failure.message);
    },
    (addresses) => addresses,
  );
});

