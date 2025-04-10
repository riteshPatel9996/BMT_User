import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/task/model/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/model/service_note_model.dart';
import 'package:bookmytask/feature/task/model/service_procedure_step_model.dart';
import 'package:bookmytask/feature/task/repository/task_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseTaskRepository implements TaskRepository {
  final Ref ref;

  SupabaseTaskRepository(this.ref, this.supabase);
  final SupabaseClient supabase;

  @override
  Future<Either<Failure, List<InclusionExclusionModel>>>
      fetchInclusionExclusionList() async {
    try {
      final response = await supabase
          .from('inclusion_exclusion_list_view')
          .select('*')
          .eq('service_id', 12);

      final list = response
          .map<InclusionExclusionModel>(
              (e) => InclusionExclusionModel.fromMap(e))
          .toList();

      return Right(list);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceNoteModel>>> fetchServiceNotes() async {
    try {
      final response =
          await supabase.from('service_notes').select().eq('service_id', 12);

      final notes = response.map((e) => ServiceNoteModel.fromMap(e)).toList();
      return Right(notes);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceProcedureStepModel>>>
      fetchProcedureSteps() async {
    try {
      final response = await supabase
          .from('service_procedure_steps')
          .select()
          .eq('service_id', 12)
          .order('step_order', ascending: true);

      final steps = response
          .map<ServiceProcedureStepModel>(
              (e) => ServiceProcedureStepModel.fromMap(e))
          .toList();

      return Right(steps);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }
}
