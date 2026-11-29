import 'dart:convert';

import 'http/http.dart';

/// Thrown when the device cannot reach the Graph API.
class NetworkException implements Exception {
  /// Creates a network exception.
  NetworkException(this.message, [this.cause]);

  /// Human readable description.
  final String message;

  /// Original error, when available.
  final Object? cause;

  @override
  String toString() => 'NetworkException: $message';
}

/// Thrown when the API returns a body that is not valid JSON.
class JsonFormatException implements Exception {
  /// Creates a JSON format exception.
  const JsonFormatException(this.message);

  /// Human readable description.
  final String message;

  @override
  String toString() => 'JsonFormatException: $message';
}

/// A legacy exception retained for backwards compatibility.
class HttpException implements Exception {
  /// Creates an HTTP exception.
  HttpException(this.message);

  /// Human readable description.
  final String message;

  @override
  String toString() => 'HttpException: $message';
}

/// An error returned by the WhatsApp Cloud API.
class WhatsAppException implements Exception {
  /// Creates an API exception.
  WhatsAppException(
    this.message, {
    this.statusCode,
    this.errorCode,
    this.errorSubcode,
    this.errorType,
    this.fbtraceId,
    this.details,
  });

  /// Human readable error message.
  final String message;

  /// HTTP status code, when the error came from an HTTP response.
  final int? statusCode;

  /// Graph API numeric error code.
  final String? errorCode;

  /// Graph API error subcode.
  final String? errorSubcode;

  /// Graph API error type.
  final String? errorType;

  /// Trace ID useful when contacting Meta support.
  final String? fbtraceId;

  /// The full `error` object from the API response.
  final Map<String, dynamic>? details;

  @override
  String toString() {
    var result = 'WhatsAppException: $message';
    if (statusCode != null) result += ' (Status: $statusCode)';
    if (errorCode != null) result += ' (Error Code: $errorCode)';
    if (errorSubcode != null) result += ' (Subcode: $errorSubcode)';
    if (errorType != null) result += ' (Error Type: $errorType)';
    if (fbtraceId != null) result += ' (Trace: $fbtraceId)';
    if (details != null) result += ' (Details: $details)';
    return result;
  }

  /// Creates an exception from a non-2xx API response.
  factory WhatsAppException.fromResponse(WhatsAppHttpResponse response) {
    Map<String, dynamic>? decodedBody;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        decodedBody = decoded;
      }
    } on FormatException {
      return WhatsAppException(
        'Server returned a non-JSON error response '
        '(HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    } catch (exception) {
      return WhatsAppException(
        'Could not parse the WhatsApp API error response: $exception',
        statusCode: response.statusCode,
      );
    }

    final error = decodedBody?['error'];
    if (error is! Map) {
      return WhatsAppException(
        'Server returned an unknown error (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    final details = Map<String, dynamic>.from(error);
    final message = error['message']?.toString() ?? 'Unknown error';
    final code = error['code']?.toString();
    final subcode = error['error_subcode']?.toString();
    final type = error['type']?.toString();
    final traceId = error['fbtrace_id']?.toString();
    final statusCode = response.statusCode;

    if (statusCode == 401 || statusCode == 403 || code == '190') {
      return WhatsAppAuthenticationException(
        message,
        statusCode: statusCode,
        errorCode: code,
        errorSubcode: subcode,
        fbtraceId: traceId,
        details: details,
      );
    }

    if (statusCode == 429 ||
        code == '4' ||
        code == '80007' ||
        code == '130429' ||
        code == '131048' ||
        code == '131056' ||
        type == 'RateLimitException') {
      return WhatsAppRateLimitException(
        message,
        statusCode: statusCode,
        errorCode: code,
        errorSubcode: subcode,
        fbtraceId: traceId,
        details: details,
      );
    }

    if (statusCode >= 500) {
      return WhatsAppServerException(
        message,
        statusCode: statusCode,
        errorCode: code,
        errorSubcode: subcode,
        fbtraceId: traceId,
        details: details,
      );
    }

    if (statusCode >= 400 && statusCode < 500) {
      return WhatsAppValidationException(
        message,
        statusCode: statusCode,
        errorCode: code,
        errorSubcode: subcode,
        fbtraceId: traceId,
        details: details,
      );
    }

    return WhatsAppException(
      message,
      statusCode: statusCode,
      errorCode: code,
      errorSubcode: subcode,
      errorType: type,
      fbtraceId: traceId,
      details: details,
    );
  }
}

/// An authentication or permission error.
class WhatsAppAuthenticationException extends WhatsAppException {
  /// Creates an authentication exception.
  WhatsAppAuthenticationException(
    String message, {
    int? statusCode,
    String? errorCode,
    String? errorSubcode,
    String? fbtraceId,
    Map<String, dynamic>? details,
  }) : super(
          message,
          statusCode: statusCode,
          errorCode: errorCode,
          errorSubcode: errorSubcode,
          errorType: 'authentication',
          fbtraceId: fbtraceId,
          details: details,
        );
}

/// A rate limit or throughput error.
class WhatsAppRateLimitException extends WhatsAppException {
  /// Creates a rate limit exception.
  WhatsAppRateLimitException(
    String message, {
    int? statusCode,
    String? errorCode,
    String? errorSubcode,
    String? fbtraceId,
    Map<String, dynamic>? details,
  }) : super(
          message,
          statusCode: statusCode,
          errorCode: errorCode,
          errorSubcode: errorSubcode,
          errorType: 'rate_limit',
          fbtraceId: fbtraceId,
          details: details,
        );
}

/// An invalid parameter or request error.
class WhatsAppValidationException extends WhatsAppException {
  /// Creates a validation exception.
  WhatsAppValidationException(
    String message, {
    int? statusCode,
    String? errorCode,
    String? errorSubcode,
    String? fbtraceId,
    Map<String, dynamic>? details,
  }) : super(
          message,
          statusCode: statusCode,
          errorCode: errorCode,
          errorSubcode: errorSubcode,
          errorType: 'validation',
          fbtraceId: fbtraceId,
          details: details,
        );
}

/// A `5xx` error returned by Meta.
class WhatsAppServerException extends WhatsAppException {
  /// Creates a server exception.
  WhatsAppServerException(
    String message, {
    int? statusCode,
    String? errorCode,
    String? errorSubcode,
    String? fbtraceId,
    Map<String, dynamic>? details,
  }) : super(
          message,
          statusCode: statusCode,
          errorCode: errorCode,
          errorSubcode: errorSubcode,
          errorType: 'server',
          fbtraceId: fbtraceId,
          details: details,
        );
}
