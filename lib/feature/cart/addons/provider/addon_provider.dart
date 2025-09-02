import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/cart/addons/repository/addon_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final addOnsProvider = FutureProvider.family
    .autoDispose<List<AddOnModel>, int>((ref, serviceId) async {
  final result = await ref.watch(addonRepositoryProvider).getAddonsApi(serviceId: serviceId);
  return result.fold(
        (failure) {
      throw Exception(failure.message);
    },
        (addons) {
      return addons;
    },
  );
});
