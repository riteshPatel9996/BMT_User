import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/prefs_keys.dart';
import '../../../core/provider/shared_prefs_provider.dart';
import '../../task/repositories/task_repository.dart';

final getUserPackageBookingsProvider = FutureProvider<List<UserPackage>>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
  final result = await repository.getUserPackageBookings(userId!);
  return result.fold(
        (failure) => throw Exception(failure.message),
        (options) => options,
  );
});