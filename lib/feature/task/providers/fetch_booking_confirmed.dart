import 'package:bookmytask/feature/task/models/booking_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


final bookingConfirmedProvider =
FutureProvider.family<BookingModel, int>((ref, bookingId) async {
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


final fetchAllBookingProvider =
FutureProvider<List<BookingModel>>((ref) async {
  final result = await ref.watch(taskRepositoryProvider).fetchAllBookings();
  return result.fold(
        (f) {
      throw Exception(f.message);
    },
        (r) => r,
  );
});
