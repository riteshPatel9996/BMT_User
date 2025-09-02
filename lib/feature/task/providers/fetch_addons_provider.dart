// import 'package:bookmytask/core/constants/prefs_keys.dart';
// import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
// import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
// import 'package:bookmytask/feature/task/repositories/task_repository.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
//
// final addOnsProvider = FutureProvider.family
//     .autoDispose<List<AddOnModel>, int>((ref, serviceId) async {
//   print('addOnsProvider: Fetching addons for service ID: $serviceId');
//   final result = await ref.watch(taskRepositoryProvider).getAddonsApi(serviceId: serviceId);
//
//   return result.fold(
//     (failure) {
//       print('addOnsProvider: Error fetching addons: ${failure.message}');
//       throw Exception(failure.message);
//     },
//     (addons) {
//       print('addOnsProvider: Successfully fetched ${addons.length} addons');
//       for (final addon in addons) {
//         print('addOnsProvider: Addon - ID: ${addon.id}, Name: ${addon.name}, Type: ${addon.pricingModel}, Membership: ${addon.membershipName}');
//       }
//       return addons;
//     },
//   );
// });
