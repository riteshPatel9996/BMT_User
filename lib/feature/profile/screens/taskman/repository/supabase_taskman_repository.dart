import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/profile/screens/taskman/model/taskman_rating_model.dart';
import 'package:bookmytask/feature/profile/screens/taskman/repository/taskman_repsitory.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseTaskmanRepository implements TaskmanRepository {
  final SupabaseClient supabase;

  SupabaseTaskmanRepository({required this.supabase});

  @override
  Future<Either<Failure, List<TaskmanRatingModel>>> getTaskmanRatings(
      int taskmanId) async {
    try {
      final response = await supabase
          .from('taskman_ratings')
          .select('*')
          .eq('taskman_id', taskmanId);
      return Right(response
          .map<TaskmanRatingModel>((e) => TaskmanRatingModel.fromMap(e))
          .toList());
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }
}
