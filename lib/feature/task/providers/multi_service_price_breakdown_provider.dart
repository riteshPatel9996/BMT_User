import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final multiServiceBreakdownPriceProvider = FutureProvider.family<BreakDownPrice, Map<String, dynamic>>((ref, apiData) async {
  try {
    final result = await ref.read(taskRepositoryProvider).getMultiServiceBreakdownPrice(apiData);
    return result.fold<BreakDownPrice>(
      (f) {
        throw Exception(f.message);
      },
      (r) {
        return r;
      },
    );
  } catch (e) {
    print("EXCEPTION in multiServiceBreakdownPriceProvider: $e");
    print("Stack trace: ${StackTrace.current}");
    rethrow;
  }
}); 