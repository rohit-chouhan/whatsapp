/// Base class for WhatsApp API responses that provides common error handling
/// functionality.
abstract class WhatsAppBaseResponse {
  final Map<String, dynamic> _fullResponse;

  WhatsAppBaseResponse(this._fullResponse);

  /// Gets the complete, raw JSON response from the API.
  ///
  /// This can be useful for debugging or accessing other data not directly
  /// exposed by this class's properties.
  Map<String, dynamic> getFullResponse() {
    return _fullResponse;
  }

  /// Checks if the operation was successful.
  ///
  /// This method should be implemented by subclasses to define what
  /// constitutes success for their specific response type.
  bool isSuccess();

  Map<String, dynamic>? get _error {
    final error = _fullResponse['error'];
    return error is Map ? Map<String, dynamic>.from(error) : null;
  }

  /// Retrieves a descriptive error message if the operation failed.
  String getErrorMessage() {
    if (isSuccess()) {
      return '';
    }
    return _error?['message']?.toString() ?? 'Unknown error occurred.';
  }

  /// Gets the numeric error code from a failed operation.
  int? getErrorCode() {
    if (isSuccess()) {
      return 0;
    }
    final value = _error?['code'];
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '');
  }

  /// Gets the Graph API error subcode, if present.
  int? getErrorSubcode() {
    final value = _error?['error_subcode'];
    if (value is int) {
      return value;
    }
    return int.tryParse(value?.toString() ?? '');
  }

  /// Gets the type of error from a failed operation.
  String? getErrorType() {
    if (isSuccess()) {
      return '';
    }
    return _error?['type']?.toString() ?? 'Unknown error type.';
  }

  /// Gets the Meta trace ID, when the API returned one.
  String? getFbtraceId() => _error?['fbtrace_id']?.toString();
}
