import 'package:bookmytask/feature/profile/model/booking_addon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import '../model/user_action_booking.dart';

// Real-time user actions provider using repository stream methods
final userActionsBookingRealtimeProvider = StreamProvider.family<List<UserBookingAction>, int>(
      (ref, bookingId) {
    return ref.watch(taskRepositoryProvider).streamUserActionsBooking(
      bookingId: bookingId,
    );
  },
);

final taskManAddedAddonsProvider = StreamProvider.family<List<BookingAddon>, int>(
      (ref, bookingId) {
    return ref.watch(taskRepositoryProvider).streamBookingAddons(
      bookingId: bookingId,
    );
  },
);


// Check if there are pending addon actions (real-time)
final pendingAddonActionsProvider = StreamProvider.family<List<UserBookingAction>, int>(
      (ref, bookingId) {
    return ref.watch(userActionsBookingRealtimeProvider(bookingId).stream)
        .map((userActions) => userActions.where((action) =>
    action.action == 'addon' &&
        ((action.actionType == 'payment_required' && action.status == 'pending') ||
            (action.actionType == 'otp_verification_pending' && action.status == 'pending'))
    ).toList());
  },
);