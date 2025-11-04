import 'package:bookmytask/feature/profile/repository/profile_repository.dart';
import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/models/user_package.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/prefs_keys.dart';
import '../../../core/provider/shared_prefs_provider.dart';
import '../../profile/model/service_booking_model.dart';

final bookingConfirmedProvider =
    FutureProvider.family.autoDispose<BookingModel, int>((ref, bookingId) async {
  final result = await ref.watch(taskRepositoryProvider).fetchBookingById(
        bookingId,
      );
  return result.fold(
    (f) {
      throw Exception(f.message);
    },
    (r) => r,
  );
});

final fetchAllServiceBookingProvider =
    FutureProvider<List<BookingModel>>((ref) async {
  final result =
      await ref.watch(taskRepositoryProvider).fetchAllServiceBookings();
  return result.fold(
    (f) {
      throw Exception(f.message);
    },
    (r) => r,
  );
});

final fetchAllPackageServiceBookingProvider =
    FutureProvider.family<List<BookingModel>, int>((ref, packageId) async {
  final result = await ref
      .watch(taskRepositoryProvider)
      .fetchAllPackageBookings(packageId);
  return result.fold(
    (f) {
      throw Exception(f.message);
    },
    (r) => r,
  );
});

final fetchAvailableServicesForPackageProvider = FutureProvider.family<
    List<ServiceModel>, ({int packageId, int categoryId, int packageBookingId})>((ref, params) async {
  final result =
      await ref.read(taskRepositoryProvider).getAvailableServicesForPackage(
            packageId: params.packageId,
            categoryId: params.categoryId,
            packageBookingId: params.packageBookingId,
          );

  return result.fold((f) => throw Exception(f.message), (s) => s);
});


final packageBookingConfirmedProvider =
FutureProvider.family<UserPackage, int>((ref, bookingId) async {
  final result = await ref.watch(taskRepositoryProvider).fetchPackageBookingById(
    bookingId,
  );
  return result.fold(
        (f) {
      throw Exception(f.message);
    },
        (r) => r,
  );
});


final fetchAllServiceBookingProfileProvider =
FutureProvider.family.autoDispose<List<MultipleServiceBookingModel> ,int? >((ref,packageId) async {
  final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
  print("userId:-$userId");
  final result =
  await ref.watch(profileRepositoryProvider).fetchServicesBookings(packageId,userId!);
  return result.fold(
        (f) {
      throw Exception(f.message);
    },
        (r) {
      for (int i = 0; i < r.length; i++) {
        final booking = r[i];
        if (booking.services != null) {
          for (int j = 0; j < booking.services!.length; j++) {
            final service = booking.services![j];
          }
        }
      }
      // Filter out bookings with status 'payment_failed' or 'Payment_failed'
      final filteredBookings = r.where((booking) => 
        booking.status != 'payment_failed' && 
        booking.status != 'Payment_failed'
      ).toList();
      return filteredBookings;
    },
  );
});


final fetchPackageBookingDetailProvider =
FutureProvider.family.autoDispose<List<UserPackage> ,int? >((ref,packageId) async {
  final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
  final result =
  await ref.watch(profileRepositoryProvider).fetchUserPackageBookingDetails(packageId,userId!);
  return result.fold(
        (f) {
      throw Exception(f.message);
    },
        (r) => r,
  );
});
