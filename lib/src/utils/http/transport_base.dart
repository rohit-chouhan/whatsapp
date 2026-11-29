import 'dart:convert';
import 'dart:typed_data';

/// An HTTP request executed by a [HttpTransport].
///
/// The package ships with platform implementations for `dart:io` (Android,
/// iOS, macOS, Windows, Linux and Dart servers) and web browsers. You can
/// provide your own [HttpTransport] to add logging, proxies or test doubles.
class WhatsAppHttpRequest {
  /// Creates a request.
  const WhatsAppHttpRequest({
    required this.method,
    required this.uri,
    this.headers = const {},
    this.body,
    this.timeout = const Duration(seconds: 60),
  });

  /// HTTP method, for example `GET`, `POST` or `DELETE`.
  final String method;

  /// Fully qualified request URI.
  final Uri uri;

  /// Request headers.
  final Map<String, String> headers;

  /// Raw request body bytes, if any.
  final List<int>? body;

  /// Maximum time allowed for the request.
  final Duration timeout;

  @override
  String toString() => 'WhatsAppHttpRequest($method $uri)';
}

/// A raw HTTP response returned by a [HttpTransport].
class WhatsAppHttpResponse {
  /// Creates a response.
  const WhatsAppHttpResponse({
    required this.statusCode,
    required this.bodyBytes,
    this.headers = const {},
  });

  /// HTTP status code.
  final int statusCode;

  /// Response body bytes. Media downloads use the raw bytes.
  final Uint8List bodyBytes;

  /// Response headers. Header names are lower-cased by the bundled transports.
  final Map<String, List<String>> headers;

  /// Whether the status code is in the `2xx` range.
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// Response body decoded as UTF-8. Invalid sequences are replaced.
  String get body => utf8.decode(bodyBytes, allowMalformed: true);

  /// Returns the first value of [name], case-insensitively.
  String? header(String name) {
    final values = headers[name.toLowerCase()];
    if (values == null || values.isEmpty) {
      return null;
    }
    return values.first;
  }

  /// The `content-type` response header, or an empty string.
  String get contentType => header('content-type') ?? '';

  /// Body length in bytes.
  int get contentLength => bodyBytes.length;

  @override
  String toString() =>
      'WhatsAppHttpResponse($statusCode, $contentLength bytes)';
}

/// Thrown when a request cannot be completed by the transport layer
/// (DNS failure, timeout, TLS error, browser CORS error, ...).
class HttpTransportException implements Exception {
  /// Creates a transport exception.
  const HttpTransportException(this.message, [this.cause]);

  /// Human readable description.
  final String message;

  /// Original error, when available.
  final Object? cause;

  @override
  String toString() => 'HttpTransportException: $message';
}

/// Executes raw HTTP requests.
abstract class HttpTransport {
  /// Sends [request] and returns the raw response.
  ///
  /// Implementations must throw [HttpTransportException] on transport errors
  /// and must not throw for non-2xx HTTP status codes.
  Future<WhatsAppHttpResponse> send(WhatsAppHttpRequest request);
}
