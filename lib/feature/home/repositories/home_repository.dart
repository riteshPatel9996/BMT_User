import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/services/http/http_service_provider.dart';
import 'package:bookmytask/feature/home/models/category.dart';
import 'package:bookmytask/feature/home/repositories/supabase_home_repository.dart';
import 'package:bookmytask/core/provider/supabase_database_provider.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  return HomeRepositoryImpl(
      supabaseDatabase: ref.watch(supabaseDatabaseProvider),
      httpService: ref.watch(httpServiceProvider)  );
});

abstract class HomeRepository {
  Future<Either<Failure, List<CategoryModel>>> getCategories();
  Future<Either<Failure, List<CategoryModel>>> getSelectedCategories(List<int> categoryIds);

  Future<Either<Failure, List<Map<String, dynamic>>>> searchApi({
    required String searchTerm,
  });
}