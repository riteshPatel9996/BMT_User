import 'package:bookmytask/core/exceptions/failure.dart';
import 'package:bookmytask/core/services/http/http_service.dart';
import 'package:bookmytask/feature/home/models/category.dart';
import 'package:bookmytask/feature/home/models/home_data_model.dart';
import 'package:bookmytask/feature/home/repositories/home_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../task/models/service_model.dart';
import '../models/service_detail_home.dart';

class HomeRepositoryImpl implements HomeRepository {
  final SupabaseClient supabaseDatabase;
  final HttpService httpService;

  HomeRepositoryImpl(
      {required this.httpService, required this.supabaseDatabase});

  @override
  Future<Either<Failure, List<CategoryModel>>> getCategories() async {
    try {
      final response = await supabaseDatabase
          .from('categories')
          .select()
          .eq('soft_delete', false);

      final categories =
          response.map((category) => CategoryModel.fromMap(category)).toList();

      return Right(categories);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, List<CategoryModel>>> getSelectedCategories(
      List<int> categoryIds) async {
    try {
      if (categoryIds.isEmpty) {
        return const Right([]);
      }

      final response = await supabaseDatabase
          .from('categories')
          .select()
          .eq('soft_delete', false)
          .inFilter('id', categoryIds);

      final categories =
          response.map((category) => CategoryModel.fromMap(category)).toList();

      return Right(categories);
    } catch (e) {
      return Left(Failure(e.toString(), 0));
    }
  }

  @override
  Future<Either<Failure, CategoryModel>> getCategoryDetailsById(int categoryId) async {
    try {
      final response = await supabaseDatabase
          .from('categories')
          .select()
          .eq('id', categoryId)
          .eq('soft_delete', false)
          .maybeSingle();

      if (response == null) {
        return const Left(Failure('Category not found', 404));
      }

      final category = CategoryModel.fromMap(response);
      return Right(category);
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
            return const Left(
                Failure('No search results received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred during search: $e', 500));
    }
  }

  @override
  Future<Either<Failure, HomeDataModel>> getHomepageData() async {
    try {
      debugPrint("Homepage Data Request");

      final response = await httpService.get('/get_homepage_data');

      return response.fold(
        (failure) {
          debugPrint('Homepage Data API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          debugPrint('Homepage Data API Response: ${success.data}');
          if (success.data != null) {
            try {
              // Parse the response data into HomeDataModel
              final homeData = HomeDataModel.fromJson(success.data);
              return Right(homeData);
            } catch (parseError) {
              debugPrint('Homepage Data Parse Error: $parseError');
              return Left(
                  Failure('Failed to parse homepage data: $parseError', 500));
            }
          } else {
            return const Left(
                Failure('No homepage data received from API', 500));
          }
        },
      );
    } catch (e) {
      debugPrint('Homepage Data Exception: $e');
      return Left(
          Failure('Exception occurred during homepage data fetch: $e', 500));
    }
  }

  @override
  Future<Either<Failure, List<ServiceModel>>> getDiscountedOfferings({
    int? categoryId,
    bool includeFreeDiscounts = true,
    int? limit,
  }) async {
    try {
      Map<String, dynamic> queryParams = {
        'include_free_discounts': includeFreeDiscounts.toString(),
        // Always include category_id, even when null
        'category_id': categoryId ?? 'null',
      };

      if (limit != null) {
        queryParams['limit'] = limit.toString();
      }

      final response = await httpService.get(
        '/get_discounted_offerings',
        queryParams: queryParams,
      );

      return response.fold(
        (failure) {
          debugPrint('Get Discounted Offerings API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          if (success.data != null) {
            try {
              final offerings = success.data['offerings'] as List;
              final serviceList = offerings
                  .map((offering) => ServiceModel.fromJson(offering))
                  .toList();

              return Right(serviceList);
            } catch (parseError) {
              debugPrint('Get Discounted Offerings Parse Error: $parseError');
              return Left(Failure(
                  'Failed to parse discounted offerings: $parseError', 500));
            }
          } else {
            return const Left(
                Failure('No discounted offerings data received from API', 500));
          }
        },
      );
    } catch (e) {
      debugPrint('Get Discounted Offerings Exception: $e');
      return Left(Failure(
          'Exception occurred during discounted offerings fetch: $e', 500));
    }
  }

  @override
  Future<Either<Failure, List<ServiceModel>>> getHappyHourServices({
    int? categoryId,
    int? limit,
    int? offset,
  }) async {
    try {
      Map<String, dynamic> queryParams = {
        'category_id': categoryId ?? 'null',
      };

      if (limit != null) {
        queryParams['limit'] = limit.toString();
      }

      if (offset != null) {
        queryParams['offset'] = offset.toString();
      }

      final response = await httpService.get(
        '/get_happy_hour_services',
        queryParams: queryParams,
      );

      return response.fold(
        (failure) {
          debugPrint('Get Happy Hour Services API Error: ${failure.message}');
          return Left(failure);
        },
        (success) {
          if (success.data != null) {
            try {
              final offerings = success.data['offerings'] as List;
              final serviceList = offerings
                  .map((offering) => ServiceModel.fromJson(offering))
                  .toList();

              return Right(serviceList);
            } catch (parseError) {
              debugPrint('Get Happy Hour Services Parse Error: $parseError');
              return Left(Failure(
                  'Failed to parse happy hour services: $parseError', 500));
            }
          } else {
            return const Left(
                Failure('No happy hour services data received from API', 500));
          }
        },
      );
    } catch (e) {
      debugPrint('Get Happy Hour Services Exception: $e');
      return Left(Failure(
          'Exception occurred during happy hour services fetch: $e', 500));
    }
  }

  @override
  Future<Either<Failure, ServiceModel>> getServiceDetails({
    required int serviceId,
  }) async {
    try {
      final requestBody = {
        'service_id': serviceId,
      };

      debugPrint("Get service details request: $requestBody");

      final response = await httpService.post(
        url: '/get_service_details',
        data: requestBody,
      );

      return response.fold(
            (failure) {
          debugPrint('API Error: ${failure.message}');
          return Left(failure);
        },
            (success) {
          debugPrint('API Response Data: ${success.data}');
          if (success.data != null) {
            final serviceDetails = ServiceModel.fromJson(success.data);
            debugPrint('Parsed service details for: ${serviceDetails.name}');
            return Right(serviceDetails);
          } else {
            return const Left(Failure('No data received from API', 500));
          }
        },
      );
    } catch (e) {
      return Left(Failure('Exception occurred while fetching service details: $e', 500));
    }
  }
}
