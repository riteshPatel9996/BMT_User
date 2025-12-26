import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bestSellingServicesProvider = FutureProvider.autoDispose<List<ServiceModel>?>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);
  final result = await repository.getBestSellingServices();

  return result.fold(
    (failure) {
      debugPrint('Best Selling Services Provider Error: ${failure.message}');
      return null;
    },
    (services) => services,
  );
});

