import 'package:bookmytask/feature/home/repositories/home_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../task/models/service_model.dart';

final serviceDetailsHomeProvider =
    FutureProvider.family<ServiceModel, int>(
  (ref, serviceId) async {
    final repository = ref.watch(homeRepositoryProvider);
    final result = await repository.getServiceDetails(
      serviceId: serviceId,
    );
    return result.fold(
      (failure) {
        throw Exception(failure.message);
      },
      (serviceDetails) {
        return serviceDetails;
      },
    );
  },
);
