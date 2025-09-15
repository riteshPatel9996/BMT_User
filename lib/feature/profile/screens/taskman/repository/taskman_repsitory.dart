import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/feature/profile/screens/taskman/model/taskman_rating_model.dart';
import 'package:bookmytask/feature/profile/screens/taskman/repository/supabase_taskman_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final taksmanrepositoryProvider = Provider<TaskmanRepository>((ref) {
  return SupabaseTaskmanRepository(supabase: ref.watch(supabaseDatabaseProvider));
});

abstract class TaskmanRepository {
  Future<Either<Failure, List<TaskmanRatingModel>>> getTaskmanRatings(int taskmanId);
}
