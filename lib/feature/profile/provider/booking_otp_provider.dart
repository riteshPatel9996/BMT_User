import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import '../model/booking_otp.dart';


final bookingStartOtpProvider = StreamProvider.family<BookingOtp?, int>(
      (ref, bookingId) {
    return ref.watch(taskRepositoryProvider).streamBookingOtp(
      bookingId: bookingId,
      action: 'start',
      status: '', 
    );
  },
);

final bookingEndOtpProvider = StreamProvider.family<BookingOtp?, int>(
      (ref, bookingId) {
    return ref.watch(taskRepositoryProvider).streamBookingOtp(
      bookingId: bookingId,
      action: 'end',
      status: '', 
    );
  },
);

// Addon verification OTP provider
final addonVerificationOtpProvider = StreamProvider.family<BookingOtp?, int>(
      (ref, bookingId) {
    return ref.watch(taskRepositoryProvider).streamBookingOtp(
      bookingId: bookingId,
      action: 'addon',
      status: "active" // Keep this as active only for addons
    );
  },
);