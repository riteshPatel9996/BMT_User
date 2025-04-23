import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final breakdownPriceProvider = FutureProvider.family<
    BreakDownPrice,
    (
      String serviceId,
      List<String>? addonIds,
      String? optionId
    )>((ref, params) async {
  final (serviceId, addonIds, optionId) = params;

  final result = await ref.read(taskRepositoryProvider).getBreakdownPrice(
        serviceId,
        addonIds,
        optionId,
      );

  return result.fold<BreakDownPrice>(
    (f) => throw Exception(f.message),
    (r) => r,
  );
});
