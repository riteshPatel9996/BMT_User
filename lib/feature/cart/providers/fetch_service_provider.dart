import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../task/models/service_model.dart';


final fetchServiceByIdProvider = FutureProvider.family<ServiceModel, int>((ref, serviceId) async {
  final repository = ref.watch(taskRepositoryProvider);
  final result = await repository.fetchServiceById(serviceId);
  return result.fold(
        (failure) => throw Exception(failure.message),
        (service) => service,
  );
});
