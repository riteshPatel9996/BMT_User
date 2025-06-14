import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import '../model/booking_otp.dart';

// Real-time OTP provider using repository stream methods
final bookingOtpRealtimeProvider = StreamProvider.family<BookingOtp?, ({int bookingId, String action,String active})>(
      (ref, params) {
    return ref.watch(taskRepositoryProvider).streamBookingOtp(
      bookingId: params.bookingId,
      action: params.action,
      status: params.active
    );
  },
);

// Legacy FutureProvider for backup
// final bookingOtpProvider = FutureProvider.family<BookingOtp?, ({int bookingId, String action})>(
//   (ref, params) async {
//     final result = await ref.watch(taskRepositoryProvider).fetchBookingOtp(
//       bookingId: params.bookingId,
//       action: params.action,
//     );
//     return result.fold(
//       (failure) {
//         throw Exception(failure.message);
//       },
//       (bookingOtp) => bookingOtp,
//     );
//   },
// );

final bookingStartOtpProvider = StreamProvider.family<BookingOtp?, int>(
      (ref, bookingId) {
    return ref.watch(taskRepositoryProvider).streamBookingOtp(
      bookingId: bookingId,
      action: 'start',
    );
  },
);

final bookingEndOtpProvider = StreamProvider.family<BookingOtp?, int>(
      (ref, bookingId) {
    return ref.watch(taskRepositoryProvider).streamBookingOtp(
      bookingId: bookingId,
      action: 'end',
    );
  },
);

// Addon verification OTP provider
final addonVerificationOtpProvider = StreamProvider.family<BookingOtp?, int>(
      (ref, bookingId) {
    return ref.watch(taskRepositoryProvider).streamBookingOtp(
      bookingId: bookingId,
      action: 'addon',
        status: "active"
    );
  },
);