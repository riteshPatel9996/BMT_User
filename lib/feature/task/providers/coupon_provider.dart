import 'package:bookmytask/feature/task/models/coupon_model.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:bookmytask/feature/task/providers/booking_notifier.dart';
import 'package:bookmytask/feature/cart/providers/fetch_cart_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Parameters class for the coupon request
class CouponRequestParams {
  final String bookingType;
  final Map<String, dynamic> breakdown;
  final List<int> serviceIds;
  final List<int> categoryIds;

  CouponRequestParams({
    required this.bookingType,
    required this.breakdown,
    required this.serviceIds,
    required this.categoryIds,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CouponRequestParams &&
        other.bookingType == bookingType &&
        _mapsEqual(other.breakdown, breakdown) &&
        _listsEqual(other.serviceIds, serviceIds) &&
        _listsEqual(other.categoryIds, categoryIds);
  }

  @override
  int get hashCode {
    return bookingType.hashCode ^
        breakdown.hashCode ^
        serviceIds.hashCode ^
        categoryIds.hashCode;
  }

  bool _mapsEqual(Map<String, dynamic> map1, Map<String, dynamic> map2) {
    if (map1.length != map2.length) return false;
    for (final key in map1.keys) {
      if (!map2.containsKey(key) || map1[key] != map2[key]) return false;
    }
    return true;
  }

  bool _listsEqual(List<int> list1, List<int> list2) {
    if (list1.length != list2.length) return false;
    for (int i = 0; i < list1.length; i++) {
      if (list1[i] != list2[i]) return false;
    }
    return true;
  }
}

// Provider for current coupon request parameters
final couponRequestParamsProvider = Provider<CouponRequestParams>((ref) {
  final cartAsync = ref.watch(fetchCartProvider);
  final bookingData = ref.watch(bookingProvider);

  return cartAsync.when(
    data: (cartData) {
      // Get service IDs from cart service items
      final serviceIds = cartData.cart?.serviceItems
          .map((item) => item.serviceId)
          .toList() ?? <int>[];
      
      // Get category IDs from cart service items
      final categoryIds = cartData.cart?.serviceItems
          .map((item) => item.service.categories.id)
          .toList() ?? <int>[];
      
      // Use pricing breakdown from cart, fallback to booking data
      final breakdown = cartData.cart?.pricingSummary?.toJson() ?? 
          bookingData.priceBreakdown?.toJson() ?? {};

      return CouponRequestParams(
        bookingType: 'service',
        breakdown: breakdown,
        serviceIds: serviceIds,
        categoryIds: categoryIds,
      );
    },
    loading: () => CouponRequestParams(
      bookingType: 'service',
      breakdown: {},
      serviceIds: [],
      categoryIds: [],
    ),
    error: (_, __) => CouponRequestParams(
      bookingType: 'service',
      breakdown: {},
      serviceIds: [],
      categoryIds: [],
    ),
  );
});

// Provider for fetching available coupons - similar to addOnsProvider
final couponsProvider = FutureProvider.autoDispose<CouponResponse>((ref) async {
  final params = ref.watch(couponRequestParamsProvider);
  final repository = ref.watch(taskRepositoryProvider);

  final result = await repository.getCouponsForBooking(
    bookingType: params.bookingType,
    breakdown: params.breakdown,
    serviceIds: params.serviceIds,
    categoryIds: params.categoryIds,
  );

  return result.fold(
    (failure) {
      throw Exception(failure.message);
    },
    (couponResponse) {
      return couponResponse;
    },
  );
});
