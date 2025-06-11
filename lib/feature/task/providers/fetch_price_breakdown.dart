import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final breakdownPriceProvider = FutureProvider.family<
    BreakDownPrice,
    (
    String serviceId,
    List<String>? addonIds,
    String? optionId,
    String? type,
    String? packageId
    )>((ref, params) async {
  final (serviceId, addonIds, optionId, type, packageId) = params;

  // Debug print all parameters
  print("=== PRICE BREAKDOWN DEBUG ===");
  print("Service ID: $serviceId");
  print("Addon IDs: $addonIds");
  print("Addon IDs Type: ${addonIds.runtimeType}");
  print("Addon IDs Length: ${addonIds?.length}");
  print("Option ID: $optionId");
  print("Type: $type");
  print("Package ID: $packageId");
  
  if (addonIds != null && addonIds.isNotEmpty) {
    print("Individual Addon IDs:");
    for (int i = 0; i < addonIds.length; i++) {
      print("  [$i]: '${addonIds[i]}' (Type: ${addonIds[i].runtimeType})");
    }
  }
  
  try {
    final result = await ref
        .read(taskRepositoryProvider)
        .getBreakdownPrice(serviceId, addonIds, optionId, type, packageId: packageId);

    return result.fold<BreakDownPrice>(
      (f) {
        print("ERROR in price breakdown: ${f.message}");
        throw Exception(f.message);
      },
      (r) {
        print("SUCCESS: Price breakdown received");
        print("Total price: ${r.toPay}");
        print("Subtotal: ${r.subtotal}");
        print("Items count: ${r.items?.length}");
        if (r.items != null) {
          print("Breakdown items:");
          for (var item in r.items!) {
            print("  - ${item.name}: ${item.amount} (Type: ${item.type})");
          }
        }
        print("=== END DEBUG ===");
        return r;
      },
    );
  } catch (e) {
    print("EXCEPTION in breakdownPriceProvider: $e");
    print("Stack trace: ${StackTrace.current}");
    rethrow;
  }
});
