import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/services/http/http_service.dart';
import 'package:bookmytask/feature/home/models/category.dart';
import 'package:bookmytask/feature/home/repositories/home_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeRepositoryImpl implements HomeRepository {
  final SupabaseClient supabaseDatabase;
  final HttpService httpService;

  HomeRepositoryImpl({required this.httpService,required this.supabaseDatabase});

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

  @override
  Future<Either<Failure, List<Map<String, dynamic>>>> searchApi({
    required String searchTerm,
  }) async {
    try {
      final requestBody = {
        'search_term': searchTerm,
      };
      debugPrint("Search Request Body: $requestBody");

      final response = await httpService.post(
        url: '/search',
        data: requestBody,
      );

      return response.fold(
            (failure) {
          debugPrint('Search API Error: ${failure.message}');
          return Left(failure);
        },
            (success) {
          debugPrint('Search API Response Data: ${success.data}');
          if (success.data != null) {
            // Convert response data to List<Map<String, dynamic>>
            final searchResults = <Map<String, dynamic>>[];

            if (success.data is List) {
              for (var item in success.data) {
                if (item is Map<String, dynamic>) {
                  searchResults.add({
                    'id': item['id'],
                    'name': item['name'],
                    'type': item['type'], // 'category', 'service', or 'package'
                    'object': item['object'],
                  });
                }
              }
            }

            return Right(searchResults);
          } else {
            return const Left(Failure('No search results received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred during search: $e', 500));
    }
  }

}