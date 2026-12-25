import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../data/models/api_failure.dart';

typedef ApiTokenProvider = Future<String?> Function();
typedef ApiRequestIdProvider = String Function();
typedef ApiLocaleProvider = String Function();
typedef ApiRequest = Future<http.Response> Function(
  Uri uri, {
  Map<String, String>? headers,
  Object? body,
});

class ApiClient {
  ApiClient({
    required String baseUrl,
    this.tokenProvider,
    http.Client? client,
    this.requestTimeout = const Duration(seconds: 15),
    this.maxGetRetries = 1,
    this.retryDelay = const Duration(milliseconds: 100),
    this.requestIdProvider,
    this.localeProvider,
  }) : baseUrl = baseUrl.length > 1 && baseUrl.endsWith('/')
           ? baseUrl.substring(0, baseUrl.length - 1)
           : baseUrl,
       client = client ?? http.Client();

  final String baseUrl;
  final ApiTokenProvider? tokenProvider;
  final http.Client client;
  final Duration requestTimeout;
  final int maxGetRetries;
  final Duration retryDelay;
  final ApiRequestIdProvider? requestIdProvider;

  /// Resolves the active UI language so the API answers in Indonesian or
  /// English. Mutable because the locale controller is created after the
  /// composition root.
  ApiLocaleProvider? localeProvider;

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) {
    return _request(
      (uri, {headers, body}) => client.get(uri, headers: headers),
      path,
      queryParameters: queryParameters,
      canRetry: true,
      decode: _decodeObject,
    );
  }

  /// Reads a collection response, accepting either a bare JSON array or an
  /// object whose `items` key holds the array.
  Future<List<dynamic>> getJsonList(
    String path, {
    Map<String, String>? queryParameters,
  }) {
    return _request(
      (uri, {headers, body}) => client.get(uri, headers: headers),
      path,
      queryParameters: queryParameters,
      canRetry: true,
      decode: _decodeList,
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Object? body,
    String? idempotencyKey,
  }) {
    return _request(
      (uri, {headers, body}) => client.post(uri, headers: headers, body: body),
      path,
      body: body,
      idempotencyKey: idempotencyKey,
      decode: _decodeObject,
    );
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    Object? body,
    String? idempotencyKey,
  }) {
    return _request(
      (uri, {headers, body}) => client.put(uri, headers: headers, body: body),
      path,
      body: body,
      idempotencyKey: idempotencyKey,
      decode: _decodeObject,
    );
  }

  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Object? body,
    String? idempotencyKey,
  }) {
    return _request(
      (uri, {headers, body}) =>
          client.delete(uri, headers: headers, body: body),
      path,
      body: body,
      idempotencyKey: idempotencyKey,
      decode: _decodeObject,
    );
  }

  Future<T> _request<T>(
    ApiRequest request,
    String path, {
    Map<String, String>? queryParameters,
    Object? body,
    String? idempotencyKey,
    bool canRetry = false,
    required Future<T> Function(http.Response response, String requestId)
    decode,
  }) async {
    final token = await _token();
    final requestId = requestIdProvider?.call() ?? _newRequestId();
    final locale = localeProvider?.call();
    final headers = <String, String>{
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      'x-request-id': requestId,
      if (locale != null && locale.isNotEmpty) 'Accept-Language': locale,
      if (idempotencyKey != null && idempotencyKey.isNotEmpty)
        'Idempotency-Key': idempotencyKey,
    };
    final parsedUri = Uri.parse('$baseUrl$path');
    final uri = queryParameters == null
        ? parsedUri
        : parsedUri.replace(
            queryParameters: {...parsedUri.queryParameters, ...queryParameters},
          );
    final encodedBody = body == null ? null : jsonEncode(body);
    final attempts = canRetry ? maxGetRetries + 1 : 1;

    for (var attempt = 0; attempt < attempts; attempt++) {
      try {
        final response = await request(
          uri,
          headers: headers,
          body: encodedBody,
        ).timeout(requestTimeout);
        if (_shouldRetry(response.statusCode) && attempt + 1 < attempts) {
          await _waitBeforeRetry();
          continue;
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw ApiFailure.fromResponse(response, fallbackRequestId: requestId);
        }
        return await decode(response, requestId);
      } on ApiFailure {
        rethrow;
      } on TimeoutException catch (error) {
        if (attempt + 1 < attempts) {
          await _waitBeforeRetry();
          continue;
        }
        throw ApiFailure(
          code: 'timeout',
          message: 'The request timed out.',
          requestId: requestId,
          cause: error,
        );
      } catch (error) {
        if (attempt + 1 < attempts) {
          await _waitBeforeRetry();
          continue;
        }
        throw ApiFailure(
          code: 'network_error',
          message: 'Unable to reach the server.',
          requestId: requestId,
          cause: error,
        );
      }
    }

    throw ApiFailure(
      code: 'network_error',
      message: 'Unable to reach the server.',
      requestId: requestId,
    );
  }

  Future<String?> _token() async {
    try {
      return await tokenProvider?.call();
    } catch (error) {
      throw ApiFailure(
        code: 'auth_error',
        message: 'Unable to load authentication credentials.',
        cause: error,
      );
    }
  }

  Future<Map<String, dynamic>> _decodeObject(
    http.Response response,
    String requestId,
  ) async {
    if (response.body.trim().isEmpty) return <String, dynamic>{};
    final decoded = _decodeJson(response, requestId);
    if (decoded is! Map<String, dynamic>) {
      throw ApiFailure(
        code: 'invalid_response',
        message: 'The server returned an invalid response.',
        requestId: response.headers['x-request-id'] ?? requestId,
      );
    }
    return decoded;
  }

  Future<List<dynamic>> _decodeList(
    http.Response response,
    String requestId,
  ) async {
    if (response.body.trim().isEmpty) return const [];
    final decoded = _decodeJson(response, requestId);
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      final items = decoded['items'];
      if (items is List) return items;
    }
    throw ApiFailure(
      code: 'invalid_response',
      message: 'The server returned an invalid response.',
      requestId: response.headers['x-request-id'] ?? requestId,
    );
  }

  dynamic _decodeJson(http.Response response, String requestId) {
    try {
      return jsonDecode(response.body);
    } on FormatException catch (error) {
      throw ApiFailure(
        code: 'invalid_response',
        message: 'The server returned invalid JSON.',
        requestId: response.headers['x-request-id'] ?? requestId,
        cause: error,
      );
    }
  }

  bool _shouldRetry(int statusCode) =>
      statusCode == 408 || statusCode == 429 || statusCode >= 500;

  Future<void> _waitBeforeRetry() async {
    if (retryDelay > Duration.zero) {
      await Future<void>.delayed(retryDelay);
    }
  }

  String _newRequestId() =>
      'req_${DateTime.now().microsecondsSinceEpoch}_${_nextRequestId++}';

  static int _nextRequestId = 0;
}
