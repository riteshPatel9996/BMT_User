import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:bookmytask/feature/task/model/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/repository/supabase_task_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/exceptions/failure.dart';
import '../model/service_note_model.dart';
import '../model/service_procedure_step_model.dart';

final taskRepositoryProvider = Provider(
  (ref) => SupabaseTaskRepository(ref, ref.watch(supabaseDatabaseProvider)),
);

abstract class TaskRepository {
  Future<Either<Failure, List<InclusionExclusionModel>>>
      fetchInclusionExclusionList();

  Future<Either<Failure, List<ServiceNoteModel>>> fetchServiceNotes();

  Future<Either<Failure, List<ServiceProcedureStepModel>>>
      fetchProcedureSteps();
}
