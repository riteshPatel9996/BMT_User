import 'package:bookmytask/feature/home/repositories/home_repository.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final discountedOfferingsServicesProvider = FutureProvider.autoDispose
    .family<List<ServiceModel>?, DiscountedOfferingsParams>((ref, params) async {
  final repository = ref.watch(homeRepositoryProvider);
  final result = await repository.getDiscountedOfferings(
    categoryId: params.categoryId,
    includeFreeDiscounts: params.includeFreeDiscounts,
    limit: params.limit,
  );

  return result.fold(
        (failure) {
      debugPrint('Discounted Offerings Provider Error: ${failure.message}');
      return null;
    },
        (offerings) => offerings,
  );
});


class DiscountedOfferingsParams {
  final String? categoryId;
  final bool includeFreeDiscounts;
  final int? limit;

  const DiscountedOfferingsParams({
    this.categoryId,
    this.includeFreeDiscounts = true,
    this.limit,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is DiscountedOfferingsParams &&
              runtimeType == other.runtimeType &&
              categoryId == other.categoryId &&
              includeFreeDiscounts == other.includeFreeDiscounts &&
              limit == other.limit;

  @override
  int get hashCode =>
      categoryId.hashCode ^ includeFreeDiscounts.hashCode ^ limit.hashCode;
}