import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../task/repositories/task_repository.dart';

final getUserPackageBookingsProvider = FutureProvider<List<UserPackage>>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  final result = await repository.getUserPackageBookings();
  return result.fold(
        (failure) => throw Exception(failure.message),
        (options) => options,
  );
});