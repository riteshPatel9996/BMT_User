import 'package:bookmytask/feature/profile/screens/taskman/model/taskman_rating_model.dart';
import 'package:bookmytask/feature/profile/screens/taskman/repository/taskman_repsitory.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final getTaskmanRatingsProvider = FutureProvider.family<List<TaskmanRatingModel>,int>((ref,taskmanId) async {
  final result = await ref.watch(taksmanrepositoryProvider).getTaskmanRatings(taskmanId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (ratings) => ratings,
  );
});