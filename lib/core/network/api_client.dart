import 'dart:convert';

import 'package:dio/dio.dart';

import '../storage/token_storage.dart';
import 'api_exception.dart';

/// Single HTTP client of the app, pointed at the ERP gateway.
///
/// - adds `Authorization: Bearer` and `Accept-Language`;
/// - on 401, refreshes the token pair once (requests are queued meanwhile)
///   and replays the request; when refreshing fails, [onSessionExpired] runs;
/// - unwraps the `{result, data}` envelope and turns errors into
///   [ApiException].
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.tokens,
    this.languageCode = 'vi',
    this.onSessionExpired,
    Dio? dio,
    Dio? refreshDio,
  }) : dio = dio ?? Dio() {
    this.dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 15)
      ..receiveTimeout = const Duration(seconds: 30)
      ..contentType = Headers.jsonContentType;
    _refreshDio = refreshDio ?? Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      contentType: Headers.jsonContentType,
    ));
    this.dio.interceptors.add(QueuedInterceptorsWrapper(
          onRequest: _onRequest,
          onError: _onError,
        ));
  }

  final Dio dio;
  late final Dio _refreshDio;
  final TokenStorage tokens;
  String languageCode;
  void Function()? onSessionExpired;

  /// Paths that never carry a token and never trigger a refresh.
  static const _publicPaths = [
    '/auth/login',
    '/auth/refresh-token',
    '/auth/initial-password',
    '/auth/forgot-password',
    '/auth/reset-password',
  ];

  bool _isPublic(String path) => _publicPaths.any(path.startsWith);

  Future<void> _onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    options.headers['Accept-Language'] = languageCode;
    if (!_isPublic(options.path)) {
      final token = await tokens.accessToken;
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  Future<void> _onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    final retried = request.extra['retried'] == true;
    if (err.response?.statusCode != 401 || _isPublic(request.path) || retried) {
      return handler.next(err);
    }
    // Another queued request may already have refreshed the pair.
    final sent = request.headers['Authorization'];
    final current = await tokens.accessToken;
    final alreadyRefreshed = current != null && sent != 'Bearer $current';
    if (!alreadyRefreshed && !await _refresh()) {
      await tokens.clear();
      onSessionExpired?.call();
      return handler.next(err);
    }
    try {
      final token = await tokens.accessToken;
      request.headers['Authorization'] = 'Bearer $token';
      request.extra['retried'] = true;
      handler.resolve(await dio.fetch(request));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<bool> _refresh() async {
    final refreshToken = await tokens.refreshToken;
    if (refreshToken == null) return false;
    try {
      final res = await _refreshDio.post('/auth/refresh-token',
          data: {'refreshToken': refreshToken});
      final data = (res.data as Map)['data'] as Map;
      await tokens.save(
        accessToken: data['accessToken'] as String,
        refreshToken: data['refreshToken'] as String,
      );
      return true;
    } on DioException {
      return false;
    }
  }

  /// GET returning `data` of the envelope.
  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _send(() => dio.get(path, queryParameters: query));

  Future<T> post<T>(String path, {Object? body, Map<String, dynamic>? headers}) =>
      _send(() => dio.post(path, data: body, options: Options(headers: headers)));

  Future<T> put<T>(String path, {Object? body}) =>
      _send(() => dio.put(path, data: body));

  Future<T> delete<T>(String path) => _send(() => dio.delete(path));

  /// Raw bytes (PDF). Error bodies are still JSON and become [ApiException].
  Future<List<int>> getBytes(String path, {Map<String, dynamic>? query}) async {
    try {
      final res = await dio.get<List<int>>(path,
          queryParameters: query, options: Options(responseType: ResponseType.bytes));
      return res.data ?? const [];
    } on DioException catch (e) {
      final data = e.response?.data;
      if (data is List<int>) {
        try {
          final decoded = jsonDecode(utf8.decode(data));
          throw ApiException.fromDio(DioException(
            requestOptions: e.requestOptions,
            response: Response(
                requestOptions: e.requestOptions, statusCode: e.response?.statusCode, data: decoded),
          ));
        } on FormatException {
          // Not JSON: fall through to the generic error.
        }
      }
      throw ApiException.fromDio(e);
    }
  }

  Future<T> _send<T>(Future<Response> Function() call) async {
    try {
      final res = await call();
      final body = res.data;
      if (body is Map && body.containsKey('result')) {
        if (body['result'] != true) {
          throw ApiException(
            code: body['code'] as String?,
            message: (body['message'] as String?) ?? 'Unexpected error',
            status: res.statusCode,
            traceId: body['traceId'] as String?,
          );
        }
        return body['data'] as T;
      }
      return body as T;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
