import 'dart:convert';

import 'package:whatsapp/src/utils/exception.dart';
import 'package:whatsapp/src/utils/http/http.dart';
import 'package:whatsapp/src/utils/request.dart';

/// Base class for all WhatsApp service classes providing common functionality.
abstract class BaseService {
  /// The access token for WhatsApp Cloud API authentication.
  final String accessToken;

  /// The phone number ID used as the sender in API requests.
  final String fromNumberId;

  /// The request utility for making HTTP calls.
  final Request request;

  /// Creates an instance of [BaseService].
  ///
  /// [accessToken] The access token for authentication.
  /// [fromNumberId] The sender phone number ID.
  /// [request] The request utility instance.
  BaseService(this.accessToken, this.fromNumberId, this.request);

  /// Common headers for WhatsApp API requests.
  Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      };

  /// Parses a successful response and throws for HTTP errors.
  T handleResponse<T>(
    WhatsAppHttpResponse response,
    T Function(Map<String, dynamic>) successParser,
  ) {
    if (!response.isSuccess) {
      throw WhatsAppException.fromResponse(response);
    }

    final body = response.body.trim();
    if (body.isEmpty) {
      throw JsonFormatException(
        'The API returned an empty response body (HTTP ${response.statusCode}).',
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } on FormatException catch (exception) {
      throw JsonFormatException('Failed to parse JSON response: $exception');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const JsonFormatException(
        'Expected the API response to be a JSON object.',
      );
    }
    return successParser(decoded);
  }

  /// Executes an API call and maps transport and parsing errors.
  Future<T> executeApiCall<T>(
    Future<WhatsAppHttpResponse> Function() apiCall,
    T Function(Map<String, dynamic>) successParser,
  ) async {
    late final T parsed;
    try {
      final response = await apiCall();
      parsed = handleResponse(response, successParser);
    } on HttpTransportException catch (exception) {
      throw NetworkException(exception.message, exception.cause);
    } on NetworkException {
      rethrow;
    } on JsonFormatException {
      rethrow;
    } on WhatsAppException {
      rethrow;
    } on FormatException catch (exception) {
      throw JsonFormatException('Failed to parse JSON response: $exception');
    } catch (exception) {
      throw WhatsAppException('An unexpected error occurred: $exception');
    }
    return parsed;
  }

  /// Creates a message body with the common WhatsApp fields.
  Map<String, dynamic> createMessageBody(
    String type,
    String phoneNumber,
    Map<String, dynamic> content,
  ) {
    final recipient = phoneNumber.trim();
    if (recipient.isEmpty) {
      throw ArgumentError.value(
        phoneNumber,
        'phoneNumber',
        'A recipient phone number is required.',
      );
    }

    return {
      'messaging_product': 'whatsapp',
      'recipient_type': 'individual',
      'to': recipient,
      'type': type,
      type: content,
    };
  }
}
