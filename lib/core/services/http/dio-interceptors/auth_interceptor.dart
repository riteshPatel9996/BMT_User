import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../router/app_router.dart';

final authInterceptorProvider = Provider<AuthInterceptor>((ref) {
  return AuthInterceptor(ref);
});

class AuthInterceptor implements Interceptor {
  AuthInterceptor(this.ref);

  final Ref ref;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Handle connection errors - don't try to refresh session for network issues
    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.connectionTimeout) {
      // For connection errors, just pass through - let the error handler deal with it
      handler.next(err);
      return;
    }

    // Handle authentication errors
    if (err.response?.statusCode == 401) {
      // Try to refresh token using Supabase's built-in method
      try {
        print('401 error - attempting to refresh session...');
        final response = await Supabase.instance.client.auth.refreshSession();

        if (response.session != null) {
          print('Session refreshed successfully');
          // Retry the original request with the refreshed session
          final newToken = response.session!.accessToken;
          final options = err.requestOptions;
          options.headers['Authorization'] = 'Bearer $newToken';

          final retryResponse = await Dio().fetch(options);
          handler.resolve(retryResponse);
          return;
        }
      } catch (e) {
        print('Session refresh failed: $e');
      }

      // If refresh fails, sign out
      await _signOut();
    }

    handler.next(err);
  }

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    // Get current session from Supabase - it handles token refresh automatically
    final session = Supabase.instance.client.auth.currentSession;

    if (session != null) {
      options.headers['Authorization'] = 'Bearer ${session.accessToken}';
      if (kDebugMode) {
        print('Authorization Header: Bearer ${session.accessToken.substring(0, 20)}...');
      }
    } else {
      // This is fine for public endpoints - only log in debug mode
      if (kDebugMode) {
        print('No session found - Authorization header not set (this is OK for public endpoints)');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }

  Future<void> _signOut() async {
    await ref.read(prefsProvider).clear();
    await Supabase.instance.client.auth.signOut();
    ref.read(routerProvider).replaceAll([const LoginRoute()]);
    // ref.read(routerProvider).replaceAll([const EmailLoginRoute()]);
  }
}
