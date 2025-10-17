import 'package:bookmytask/core/config/config.dart';
import 'package:bookmytask/core/constants/prefs_keys.dart';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:dio/dio.dart';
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
  void onError(DioError err, ErrorInterceptorHandler handler) async {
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
      print('Authorization Header: Bearer ${session.accessToken}');
    } else {
      print('No session found - Authorization header not set');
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
