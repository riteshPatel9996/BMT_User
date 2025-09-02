import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/task/models/booking_data.dart';
import 'package:bookmytask/feature/task/models/service_price_breakdown.dart';
import 'package:bookmytask/feature/user/model/address_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final bookingProvider =
    NotifierProvider<BookingNotifier, BookingData>(() => BookingNotifier());

class BookingNotifier extends Notifier<BookingData> {
  @override
  BookingData build() => BookingData();

  void resetAddons() {
    state = state.copyWith(addons: []);
  }

  // Toggle an addon in list - add if not present, remove if exists
  void toggleAddon(AddOnModel addon) {
    if (addon.id == null) return;
    final updatedAddons = List<AddOnModel>.from(state.addons);
    final existingIndex = updatedAddons.indexWhere((a) => a.id == addon.id);

    if (existingIndex >= 0) {
      updatedAddons.removeAt(existingIndex);
    } else {
      updatedAddons.add(addon);
    }

    state = state.copyWith(addons: updatedAddons);
  }

  void updateNotes(String notes) {
    state = state.copyWith(notes: notes);
  }

  void updateNameAndPhoneNumber(String name, String phoneNumber) {
    state = state.copyWith(name: name, phoneNumber: phoneNumber);
  }

  void updateAddress(AddressModel address) {
    state = state.copyWith(address: address);
  }

  void updateTaskSchedule(DateTime taskSchedule) {
    state = state.copyWith(taskSchedule: taskSchedule);
  }

  void updatePriceBreakdown(BreakDownPrice breakdown) {
    state = state.copyWith(priceBreakdown: breakdown);
  }

  // Reset all booking data to initial empty state
  void reset() {
    state = BookingData();
  }
}

final isLoadingBookingProvider = StateProvider<bool>((ref) => false);
