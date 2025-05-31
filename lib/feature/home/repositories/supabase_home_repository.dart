import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/feature/home/models/category.dart';
import 'package:bookmytask/feature/home/repositories/home_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeRepositoryImpl implements HomeRepository {
  final SupabaseClient supabaseDatabase;

  HomeRepositoryImpl({required this.supabaseDatabase});

  @override
  Future<Either<Failure, List<CategoryModel>>> getCategories() async {
    try {
      final response = await supabaseDatabase
          .from('categories')
          .select()
          .eq('soft_delete', false);

      final categories = response
          .map((category) => CategoryModel.fromMap(category))
          .toList();

      return Right(categories);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<CategoryModel>>> getSelectedCategories(List<int> categoryIds) async {
    try {
      if (categoryIds.isEmpty) {
        return const Right([]);
      }

      final response = await supabaseDatabase
          .from('categories')
          .select()
          .eq('soft_delete', false)
          .inFilter('id', categoryIds);

      final categories = response
          .map((category) => CategoryModel.fromMap(category))
          .toList();

      return Right(categories);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

}