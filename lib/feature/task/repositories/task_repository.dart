import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/feature/task/models/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/models/service.dart';
import 'package:bookmytask/feature/task/models/service_note_model.dart';
import 'package:bookmytask/feature/task/models/service_procedure_step_model.dart';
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
  Future<Either<Failure, List<ServiceModel>>> getServicesByTag(
      int categoryId, int tagId);
  Future<Either<Failure, List<InclusionExclusionModel>>>
      fetchInclusionExclusionList();
  Future<Either<Failure, List<ServiceNoteModel>>> fetchServiceNotes();
  Future<Either<Failure, List<ServiceProcedureStepModel>>>
      fetchProcedureSteps();
}