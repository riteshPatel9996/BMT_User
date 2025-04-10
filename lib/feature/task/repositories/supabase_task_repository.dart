import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/task/models/inclusion_exclusion_model.dart';
import 'package:bookmytask/feature/task/models/service.dart';
import 'package:bookmytask/feature/task/models/service_note_model.dart';
import 'package:bookmytask/feature/task/models/service_procedure_step_model.dart';
import 'package:bookmytask/feature/task/models/tag.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TaskRepositoryImpl implements TaskRepository {
  final SupabaseClient supabaseDatabase;

  TaskRepositoryImpl({required this.supabaseDatabase});

  @override
  Future<Either<Failure, List<TagModel>>> getTags() async {
    try {
      final response = await supabaseDatabase
          .from('service_tags')
          .select()
          .eq('soft_delete', false);

      final tags = response.map((tag) => TagModel.fromMap(tag)).toList();

      return Right(tags);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceModel>>> getServices(
      int categoryId) async {
    print("Getting services for $categoryId");
    try {
      final response = await supabaseDatabase
          .from('service_category_view')
          .select()
          .eq('category_id', categoryId)
          .eq('soft_delete', false);

      final services =
          response.map((service) => ServiceModel.fromJson(service)).toList();

      return Right(services);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceModel>>> getServicesByTag(
      int categoryId, int tagId) async {
    try {
      final response = await supabaseDatabase
          .from('service_category_tags_view')
          .select()
          .eq('category_id', categoryId)
          .eq('tag_id', tagId)
          .eq('soft_delete', false);

      final services =
          response.map((service) => ServiceModel.fromJson(service)).toList();

      return Right(services);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<InclusionExclusionModel>>>
      fetchInclusionExclusionList() async {
    try {
      final response = await supabaseDatabase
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
      final response = await supabaseDatabase
          .from('service_notes')
          .select()
          .eq('service_id', 12);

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
      final response = await supabaseDatabase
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
