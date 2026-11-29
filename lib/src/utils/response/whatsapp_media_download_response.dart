import 'dart:typed_data';

import '../http/http.dart';
import 'whatsapp_base_response.dart';

/// The bytes and MIME type of a downloaded WhatsApp media file.
class WhatsAppMediaDownloadResponse extends WhatsAppBaseResponse {
  final Uint8List _bytes;
  final String _mimeType;
  final String _fileName;
  final int _statusCode;

  /// Creates a media download response.
  WhatsAppMediaDownloadResponse({
    required Uint8List bytes,
    required String mimeType,
    required String fileName,
    required int statusCode,
    required Map<String, dynamic> fullResponse,
  })  : _bytes = bytes,
        _mimeType = mimeType,
        _fileName = fileName,
        _statusCode = statusCode,
        super(fullResponse);

  /// Creates a response from a raw HTTP response.
  factory WhatsAppMediaDownloadResponse.fromResponse(
    WhatsAppHttpResponse response, {
    String fileName = '',
  }) {
    final rawContentType = response.contentType.split(';').first.trim();
    return WhatsAppMediaDownloadResponse(
      bytes: response.bodyBytes,
      mimeType: rawContentType,
      fileName: fileName,
      statusCode: response.statusCode,
      fullResponse: {
        'status_code': response.statusCode,
        'content_type': rawContentType,
        'content_length': response.bodyBytes.length,
      },
    );
  }

  /// The downloaded file bytes.
  Uint8List getBytes() => _bytes;

  /// A defensive copy of the downloaded bytes.
  Uint8List getBytesCopy() => Uint8List.fromList(_bytes);

  /// MIME type reported by the server.
  String getMimeType() => _mimeType;

  /// File name inferred from the download URL, when available.
  String getFileName() => _fileName;

  /// HTTP status code of the download.
  int getStatusCode() => _statusCode;

  /// Number of downloaded bytes.
  int getLength() => _bytes.length;

  @override
  bool isSuccess() =>
      _statusCode >= 200 && _statusCode < 300 && _bytes.isNotEmpty;
}
