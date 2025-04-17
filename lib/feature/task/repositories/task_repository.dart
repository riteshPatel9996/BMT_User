import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/feature/task/models/option.dart';
import 'package:bookmytask/feature/task/models/question.dart';
import 'package:bookmytask/feature/task/models/service.dart';
import 'package:bookmytask/feature/task/models/tag.dart';
import 'package:bookmytask/feature/task/repositories/supabase_task_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(
    supabaseDatabase: ref.watch(supabaseDatabaseProvider),
  );
});

abstract class TaskRepository {
  Future<Either<Failure, List<TagModel>>> getTags();
  Future<Either<Failure, List<ServiceModel>>> getServices(int categoryId);
  Future<Either<Failure, List<ServiceModel>>> getServicesByTag(int categoryId, int tagId);
  Future<Either<Failure, QuestionModel>> getInitialQuestion(int serviceId);
  Future<Either<Failure, List<OptionModel>>> getQuestionOptions(int questionId);
  Future<Either<Failure, List<QuestionModel>>> getNextQuestions(
      int serviceId,
      int parentQuestionId,
      int parentOptionId,
      );
  Future<Either<Failure, ServiceModel>> getServiceById(int serviceId);
}