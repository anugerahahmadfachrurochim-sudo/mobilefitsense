import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiFailure implements Exception {
  const ApiFailure({
    required this.code,
    required this.message,
    this.statusCode,
    this.field,
    this.requestId,
    this.cause,
  });

  final String code;
  final String message;
  final int? statusCode;
  final String? field;
  final String? requestId;
  final Object? cause;

  factory ApiFailure.fromResponse(
    http.Response response, {
    String? fallbackRequestId,
  }) {
    var message = 'Request failed with status ${response.statusCode}.';
    var code = 'http_${response.statusCode}';
    String? field;
    String? requestId = response.headers['x-request-id'];

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        final errorDetails = error is Map<String, dynamic> ? error : null;
        final responseMessage =
            errorDetails?['message'] ?? decoded['message'] ?? error;
        if (responseMessage is String && responseMessage.trim().isNotEmpty) {
          message = responseMessage;
        }
        final responseCode = errorDetails?['code'] ?? decoded['code'];
        if (responseCode is String && responseCode.trim().isNotEmpty) {
          code = responseCode;
        }
        final responseField = errorDetails?['field'] ?? decoded['field'];
        if (responseField is String && responseField.trim().isNotEmpty) {
          field = responseField;
        }
        final responseRequestId =
            errorDetails?['requestId'] ?? decoded['requestId'];
        if (responseRequestId is String &&
            responseRequestId.trim().isNotEmpty) {
          requestId = responseRequestId;
        }
      }
    } on FormatException {
      // Keep the deterministic HTTP fallback message.
    }

    return ApiFailure(
      code: code,
      message: message,
      statusCode: response.statusCode,
      field: field,
      requestId: requestId ?? fallbackRequestId,
    );
  }

  bool get isUnauthorized => statusCode == 401 || statusCode == 403;

  @override
  String toString() {
    final suffix = statusCode == null ? '' : ' ($statusCode)';
    return 'ApiFailure$suffix: $message';
  }
}
