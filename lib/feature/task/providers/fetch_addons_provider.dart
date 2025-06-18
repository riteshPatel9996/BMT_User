import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/feature/task/models/addons_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final addOnsProvider = FutureProvider.family
    .autoDispose<List<AddOnModel>, int>((ref, serviceId) async {
  final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
  final result =
      await ref.watch(taskRepositoryProvider).fetchAddons(serviceId, userId!);

  return result.fold(
    (failure) {
      throw Exception(failure.message);
    },
    (addresses) {
      return addresses;
    },
  );
});
