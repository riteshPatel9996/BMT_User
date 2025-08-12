import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final breakdownPriceProvider = FutureProvider.family<BreakDownPrice,(String serviceId,List<Map<String, dynamic>>? addons,String? optionId,String? type,String? packageId
    )>((ref, params) async {
  final (serviceId, addons, optionId, type, packageId) = params;

  try {
    final result = await ref.read(taskRepositoryProvider).getBreakdownPrice(serviceId, addons, optionId, type, packageId: packageId);
    return result.fold<BreakDownPrice>(
      (f) {
        throw Exception(f.message);
      },
      (r) {
        return r;
      },
    );
  } catch (e) {
    print("EXCEPTION in breakdownPriceProvider: $e");
    print("Stack trace: ${StackTrace.current}");
    rethrow;
  }
});
