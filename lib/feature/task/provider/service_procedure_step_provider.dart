import 'package:bookmytask/feature/task/model/service_procedure_step_model.dart';
import 'package:bookmytask/feature/task/repository/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final procedureStepsProvider =
    FutureProvider<List<ServiceProcedureStepModel>>((ref) async {
  final result = await ref.watch(taskRepositoryProvider).fetchProcedureSteps();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (data) => data,
  );
});
