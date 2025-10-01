import 'package:bookmytask/feature/home/repositories/home_repository.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final happyHourServicesProvider = FutureProvider.autoDispose
    .family<List<ServiceModel>?, HappyHourServicesParams>((ref, params) async {
  final repository = ref.watch(homeRepositoryProvider);
  final result = await repository.getHappyHourServices(
    categoryId: params.categoryId,
    limit: params.limit,
    offset: params.offset,
  );

  return result.fold(
    (failure) {
      debugPrint('Happy Hour Services Provider Error: ${failure.message}');
      return null;
    },
    (services) => services,
  );
});

class HappyHourServicesParams {
  final int? categoryId;
  final int? limit;
  final int? offset;

  const HappyHourServicesParams({
    this.categoryId,
    this.limit,
    this.offset,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HappyHourServicesParams &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId &&
          limit == other.limit &&
          offset == other.offset;

  @override
  int get hashCode => categoryId.hashCode ^ limit.hashCode ^ offset.hashCode;
}
