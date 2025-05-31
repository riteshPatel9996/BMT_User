import 'package:bookmytask/feature/profile/model/post_booking_addons_pricing_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fetchPostBookingPriceProvider = FutureProvider.family<
    PostBookingAddonsPricingModel, int>((ref, bookingId) async {
  final result =
  await ref.read(taskRepositoryProvider).getAddonsPricingApi(
    bookingId: bookingId,
  );
  return result.fold((f) => throw Exception(f.message), (r) => r);
});
