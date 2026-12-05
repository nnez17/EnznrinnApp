import 'package:dio/dio.dart';

import 'package:enznrinn/core/config/env.dart';
import 'package:enznrinn/core/errors/api_exception.dart';

/// Dio client for the Go API.
///
/// - Base path `/api/v1`
/// - One keep-alive connection reused across requests (no TCP/TLS handshake
///   per call — the dominant cost against a remote host)
/// - Parses the standard error envelope into [ApiException]
class ApiClient {
  ApiClient({Dio? dio, String? baseUrl})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: (baseUrl ?? Env.apiBaseUrl) + Env.apiPrefix,
              connectTimeout: Env.requestTimeout,
              receiveTimeout: Env.requestTimeout,
              sendTimeout: Env.requestTimeout,
              contentType: Headers.jsonContentType,
              responseType: ResponseType.json,
              // gzip: JSON ledgers compress ~8x, and the client can decode it
              // for free. Enabled explicitly because it is off by default on
              // some platforms.
              headers: const {'Accept-Encoding': 'gzip'},
              validateStatus: (_) => true,
            ),
          );

  final Dio _dio;

  Dio get raw => _dio;

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _send<T>(() => _dio.get<dynamic>(path, queryParameters: query));

  Future<T> post<T>(String path, [Object? body]) =>
      _send<T>(() => _dio.post<dynamic>(path, data: body));

  Future<T> put<T>(String path, [Object? body]) =>
      _send<T>(() => _dio.put<dynamic>(path, data: body));

  Future<T> delete<T>(String path) =>
      _send<T>(() => _dio.delete<dynamic>(path));

  Future<T> _send<T>(Future<Response<dynamic>> Function() request) async {
    try {
      final res = await request();
      final status = res.statusCode ?? 0;
      final data = res.data;
      if (status >= 200 && status < 300) return data as T;

      final err = (data is Map && data['error'] is Map)
          ? data['error'] as Map
          : const <String, dynamic>{};
      throw ApiException(
        code: (err['code'] as String?) ?? ApiException.internalError,
        message: (err['message'] as String?) ?? ApiException.serverMessage,
        status: status,
      );
    } on ApiException {
      rethrow;
    } on DioException catch (e) {
      throw ApiException(
        code: ApiException.internalError,
        message: e.type == DioExceptionType.connectionTimeout ||
                e.type == DioExceptionType.receiveTimeout
            ? ApiException.timeoutMessage
            : ApiException.networkMessage,
        status: e.response?.statusCode ?? 0,
      );
    } catch (_) {
      throw const ApiException(
        code: ApiException.internalError,
        message: ApiException.networkMessage,
        status: 0,
      );
    }
  }
}
