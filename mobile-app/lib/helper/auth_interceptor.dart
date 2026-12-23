import 'package:dio/dio.dart';
import 'auth_service.dart';

/// A Dio interceptor that listens for 401/403 responses
/// and automatically triggers logout.
class _AuthResponseInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final statusCode = err.response?.statusCode;
    if (statusCode == 401 || statusCode == 403) {
      AuthService.handleUnauthorized();
    } else if (err.response?.data is Map &&
        err.response?.data['message']?.toString() == 'Unauthenticated.') {
      AuthService.handleUnauthorized();
    }
    handler.next(err);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.data is Map &&
        response.data['message']?.toString() == 'Unauthenticated.') {
      AuthService.handleUnauthorized();
    }
    handler.next(response);
  }
}

/// Factory that creates a Dio instance pre-configured with the
/// [_AuthResponseInterceptor].  Use this everywhere instead of `Dio()`.
class DioFactory {
  DioFactory._();

  static Dio create() {
    final dio = Dio();
    dio.interceptors.add(_AuthResponseInterceptor());
    return dio;
  }
}
