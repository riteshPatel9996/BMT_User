import 'package:bookmytask/feature/profile/model/user_services_booking_detail.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/booking_detail_model.dart';
import '../repository/profile_repository.dart';

final userServiceBookingsProvider = FutureProvider.autoDispose<List<UserServiceBooking>>((ref) async {
  final result = await ref.read(profileRepositoryProvider).getUserServiceBookings();
  return result.fold(
        (failure) => throw Exception('Failed to fetch bookings: ${failure.message}'),
        (bookings) {
      return bookings.where((booking) =>
      booking.status?.toLowerCase() != 'payment_failed'
      ).toList();
    },
  );
});

final packageServiceBookingsProvider = FutureProvider.autoDispose.family<List<UserServiceBooking>, int>((ref, packageBookingId) async {
  final result = await ref.read(profileRepositoryProvider).getUserServiceBookings(
    packageBookingId: packageBookingId,
  );
  return result.fold(
        (failure) => throw Exception('Failed to fetch package bookings: ${failure.message}'),
        (bookings) {
      return bookings.where((booking) =>
      booking.status?.toLowerCase() != 'payment_failed'
      ).toList();
    },
  );
});

final getServiceBookingDetailsProvider = FutureProvider.family<BookingDetailsModel,int>((ref,bookingId) async {
  final result = await ref.read(profileRepositoryProvider).getBookingDetails(bookingId);
  return result.fold(
        (failure) => throw Exception('Failed to fetch booking details for ID $bookingId: ${failure.message}'),
        (bookings) => bookings,
  );
});