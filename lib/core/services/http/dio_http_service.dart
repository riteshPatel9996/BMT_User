import 'dart:async';
import 'package:bookmytask/core/config/config.dart';
import 'package:bookmytask/core/model/server_response.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../exceptions/failure.dart';
import 'dio-interceptors/auth_interceptor.dart';
import 'http_service.dart';

final dioHttpServiceProvider = Provider<DioHttpService>((ref) {
  return DioHttpService(ref);
});

class DioHttpService implements HttpService {
  late final Dio apiClient;
  final Ref ref;

  DioHttpService(this.ref) {
    initialize();
  }

  @override
  String get baseUrl => Config.apiBaseUrl;

  @override
  Map<String, String> headers = {
    'accept': 'application/json',
    'content-type': 'application/json'
  };

  BaseOptions get baseOptions =>
      BaseOptions(baseUrl: baseUrl, headers: headers);

  Failure handleError(dynamic data, {DioException? dioException}) {
    // Handle DioException types first
    if (dioException != null) {
      switch (dioException.type) {
        case DioExceptionType.connectionError:
          return const Failure(
            "Connection error. Please check your internet connection and try again.",
            0,
          );
        case DioExceptionType.connectionTimeout:
          return const Failure(
            "Connection timeout. Please check your internet connection and try again.",
            0,
          );
        case DioExceptionType.sendTimeout:
          return const Failure(
            "Request timeout. Please try again.",
            0,
          );
        case DioExceptionType.receiveTimeout:
          return const Failure(
            "Response timeout. Please try again.",
            0,
          );
        case DioExceptionType.badResponse:
          // Handle response data errors below
          break;
        case DioExceptionType.cancel:
          return const Failure("Request was cancelled", 0);
        case DioExceptionType.unknown:
          // Check if it's a network error
          if (dioException.message?.contains("XMLHttpRequest") == true ||
              dioException.message?.contains("network") == true) {
            return const Failure(
              "Network error. Please check your internet connection and try again.",
              0,
            );
          }
          return Failure(
            "An unexpected error occurred: ${dioException.message ?? 'Unknown error'}",
            0,
          );
        default:
          break;
      }
    }

    // Handle response data errors
    if (data is Map) {
      if (data['error'] is String) {
        return Failure(data['error'], dioException?.response?.statusCode ?? 1);
      }
      if (data['detail'] is String) {
        return Failure(data['detail'], dioException?.response?.statusCode ?? 1);
      }

      if (data['detail'] is List) {
        final err = (data['detail'] as List).firstOrNull;
        if (err != null) {
          return Failure(err['msg'], dioException?.response?.statusCode ?? 1);
        }
      }

      if (data['message'] is String) {
        return Failure(data['message'], dioException?.response?.statusCode ?? 1);
      }
    }

    // Handle authentication errors
    if (dioException?.response?.statusCode == 401) {
      return const Failure(
        "Authentication required. Please log in and try again.",
        401,
      );
    }

    if (dioException?.response?.statusCode == 403) {
      return const Failure(
        "Access denied. You don't have permission to perform this action.",
        403,
      );
    }

    return Failure(
      "Something went wrong${dioException?.message != null ? ': ${dioException!.message}' : ''}",
      dioException?.response?.statusCode ?? 1,
    );
  }

  void initialize() {
    apiClient = Dio(baseOptions);

    if (kDebugMode) {
      apiClient.interceptors.add(PrettyDioLogger(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
      ));
    }
    apiClient.interceptors.add(ref.read(authInterceptorProvider));
  }

  @override
  Future<Either<Failure, ServerResponse>> get(
    String url, {
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final Response response = await apiClient.get(url,
          queryParameters: queryParams, options: Options(headers: headers));
      return Right(ServerResponse(
          status: true,
          data: response.data,
          responseHeaders: response.headers));
    } on DioException catch (error) {
      return Left(handleError(error.response?.data, dioException: error));
    } catch (error) {
      return Left(handleError(error));
    }
  }

  @override
  Future<Either<Failure, ServerResponse>> post({
    required String url,
    Object? data,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final Response response = await apiClient.post(url,
          data: data,
          queryParameters: queryParameters,
          options: Options(headers: headers));
      return Right(ServerResponse(
          status: true,
          data: response.data,
          responseHeaders: response.headers));
    } on DioException catch (error) {
      return Left(handleError(error.response?.data, dioException: error));
    } catch (error) {
      return Left(handleError(error));
    }
  }

  @override
  Future<Either<Failure, ServerResponse>> patch({
    required String url,
    Object? data,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final Response response = await apiClient.patch(url,
          data: data, options: Options(headers: headers));
      return Right(ServerResponse(
          status: true,
          data: response.data,
          responseHeaders: response.headers));
    } on DioException catch (error) {
      return Left(handleError(error.response?.data, dioException: error));
    } catch (error) {
      return Left(handleError(error));
    }
  }

  @override
  Future<Either<Failure, ServerResponse>> put({
    required String url,
    Object? data,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final Response response = await apiClient.put(url,
          data: data, options: Options(headers: headers));
      return Right(ServerResponse(
          status: true,
          data: response.data,
          responseHeaders: response.headers));
    } on DioException catch (error) {
      return Left(handleError(error.response?.data, dioException: error));
    } catch (error) {
      return Left(handleError(error));
    }
  }

  @override
  Future<Either<Failure, ServerResponse>> delete(
    String url, {
    Object? body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final Response response = await apiClient.delete(url,
          data: body, options: Options(headers: headers));
      if (response.statusCode == 204) {
        return Right(ServerResponse(status: true, data: {}));
      } else {
        return Right(ServerResponse(status: false, data: response.data ?? {}));
      }
    } on DioException catch (error) {
      return Left(handleError(error.response?.data, dioException: error));
    } catch (error) {
      return Left(handleError(error));
    }
  }

  @override
  Future<Either<Failure, ResponseBody>> streamGet(String url,
      {Map<String, dynamic>? headers, CancelToken? cancelToken}) async {
    try {
      final res = await apiClient.get<ResponseBody>(
        url,
        cancelToken: cancelToken,
        options: Options(
          headers: {
            "Accept": "text/event-stream",
            "Cache-Control": "no-cache",
          },
          responseType: ResponseType.stream,
        ),
      );

      return Right(res.data!);
    } on DioException catch (error) {
      throw Left(handleError(error.response?.data, dioException: error));
    } catch (error) {
      throw Left(handleError(error));
    }
  }
}
