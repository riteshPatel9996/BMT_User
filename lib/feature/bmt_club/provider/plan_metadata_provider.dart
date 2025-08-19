import 'package:bookmytask/feature/bmt_club/models/subscription_offer.dart';
import 'package:bookmytask/feature/bmt_club/repository/bmt_club_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final planMetadataProvider = FutureProvider.autoDispose<List<PlanMetadataModel>>((ref) async {
  final repository = ref.watch(clubRepositoryProvider);
  final result = await repository.getPlanMetadata();

  return result.fold(
        (failure) => throw Exception(failure.message),
        (plans) => plans,
  );
});