import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/prefs_keys.dart';
import '../../../core/provider/shared_prefs_provider.dart';
import '../model/user_package_details_model.dart';

// final getUserPackageBookingsProvider = FutureProvider.autoDispose<List<UserPackage>>((ref) async {
//   final repository = ref.watch(profileRepositoryProvider);
//   final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
//   final result = await repository.getUserPackageBookings(userId!);
//   return result.fold(
//         (failure) => throw Exception(failure.message),
//         (options) => options,
//   );
// });

// API-based provider for package bookings
final getUserPackageBookingsApiProvider = FutureProvider.autoDispose<List<UserPackage>>((ref) async {
  final repository = ref.watch(profileRepositoryProvider);
  final result = await repository.getUserPackageBookingsApi();
  return result.fold(
        (failure) => throw Exception(failure.message),
        (packages) => packages,
  );
});

// API-based provider for package booking details
final getPackageBookingDetailsProvider = FutureProvider.family<PackageBookingDetailsResponse, int>((ref, packageBookingId) async {
  final repository = ref.watch(profileRepositoryProvider);
  final result = await repository.getUserPackageBookingDetailsApi(packageBookingId);
  return result.fold(
        (failure) => throw Exception(failure.message),
        (packageBookingDetails) => packageBookingDetails,
  );
});
