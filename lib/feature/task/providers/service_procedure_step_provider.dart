import 'package:bookmytask/feature/task/models/service_procedure_step_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final procedureStepsProvider =
    FutureProvider.family<List<ServiceProcedureStepModel>,int>((ref,serviceId) async {
  final result = await ref.watch(taskRepositoryProvider).fetchProcedureSteps(serviceId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});
