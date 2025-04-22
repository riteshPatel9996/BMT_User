import 'dart:developer';

import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/task/models/option.dart';
import 'package:bookmytask/feature/task/models/question.dart';
import 'package:bookmytask/feature/task/models/service.dart';
import 'package:bookmytask/feature/task/models/tag.dart';
import 'package:bookmytask/feature/task/repositories/task_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

String userId = '61d4d16b-ad05-447d-8c39-bec8a94d94f4';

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
    log("Getting services for $categoryId");
    try {
      final response = await supabaseDatabase.rpc('get_services',
          params: {'_user_id': userId, '_category_id': categoryId});
      final services = (response as List)
          .map((service) => ServiceModel.fromJson(service))
          .toList();

      return Right(services);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<ServiceModel>>> getServicesByTag(
      int categoryId, int tagId) async {
    try {
      final response = await supabaseDatabase.rpc('get_services', params: {
        '_user_id': userId,
        '_category_id': categoryId,
        '_tag_id': tagId,
      });

      final services = (response as List)
          .map((service) => ServiceModel.fromJson(service))
          .toList();

      return Right(services);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, QuestionModel>> getInitialQuestion(
      int serviceId) async {
    try {
      final response = await supabaseDatabase
          .from('questions_with_heirarchy_view')
          .select()
          .eq('service_id', serviceId)
          .isFilter('parent_question_id', null)
          .isFilter('parent_option_id', null)
          .eq('soft_delete', false)
          .single();

      return Right(QuestionModel.fromJson(response));
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<OptionModel>>> getQuestionOptions(
      int questionId) async {
    try {
      final response = await supabaseDatabase
          .rpc('get_options_with_pricing', params: {'_user_id': userId})
          .eq('question_id', questionId)
          .eq('soft_deleted', false);

      log("RESPONSE::::::::::::::: $response");

      final options = List<OptionModel>.from(
          response.map((option) => OptionModel.fromJson(option)));

      return Right(options);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<QuestionModel>>> getNextQuestions(
    int serviceId,
    int parentQuestionId,
    int parentOptionId,
  ) async {
    try {
      final response = await supabaseDatabase
          .from('questions_with_heirarchy_view')
          .select()
          .eq('service_id', serviceId)
          .eq('parent_question_id', parentQuestionId)
          .eq('parent_option_id', parentOptionId)
          .eq('soft_delete', false);

      final questions =
          response.map((question) => QuestionModel.fromJson(question)).toList();

      return Right(questions);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, ServiceModel>> getServiceById(int serviceId) async {
    try {
      final response = await supabaseDatabase
          .from('services')
          .select()
          .eq('id', serviceId)
          .single();

      return Right(ServiceModel.fromJson(response));
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }
}
