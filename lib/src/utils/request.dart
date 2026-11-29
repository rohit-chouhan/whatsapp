import 'dart:convert';
import 'dart:typed_data';

import 'exception.dart';
import 'file_bytes.dart';
import 'http/http.dart';
import 'http/multipart.dart';

/// Default Graph API version used by the package.
///
/// Meta releases a new Graph API version every few months. Override it with
/// [Request.setVersion] or by passing `apiVersion` to [Request].
const String defaultGraphApiVersion = 'v27.0';

/// Base URL of the Facebook Graph API.
const String graphApiBaseUrl = 'https://graph.facebook.com';

/// A utility class for making HTTP requests to the WhatsApp Cloud API.
///
/// The request layer is dependency-free: it uses `dart:io` on native
/// platforms and browser requests on the web. A custom [HttpTransport] can be
/// injected for logging, proxying or tests.
class Request {
  /// Creates a request helper.
  ///
  /// [transport] overrides the platform HTTP transport. [apiVersion] must look
  /// like `v27.0`. [requestTimeout] applies to JSON requests and
  /// [uploadTimeout] to media uploads and downloads.
  Request({
    HttpTransport? transport,
    String apiVersion = defaultGraphApiVersion,
    Duration requestTimeout = const Duration(seconds: 60),
    Duration uploadTimeout = const Duration(minutes: 5),
  })  : _transport = transport ?? createHttpTransport(),
        _requestTimeout = requestTimeout,
        _uploadTimeout = uploadTimeout {
    setVersion(apiVersion);
  }

  final HttpTransport _transport;
  final Duration _requestTimeout;
  final Duration _uploadTimeout;

  /// Raw response body of the latest request.
  String? response;

  /// Error type of the latest request, if it failed.
  String? error;

  /// Error message of the latest request, if it failed.
  String? errorMessage;

  /// HTTP status code of the latest request.
  int? httpCode;

  /// Message ID returned by the latest messaging request.
  String? messageId;

  /// Recipient phone number returned by the latest messaging request.
  String? phoneNumber;

  /// Media ID returned by the latest request.
  String? mediaId;

  /// Media URL returned by the latest media request.
  String? mediaUrl;

  /// Media MIME type returned by the latest media request.
  String? mediaMimeType;

  /// Media SHA-256 hash returned by the latest media request.
  String? mediaSha256;

  /// Media file size returned by the latest media request.
  String? mediaFileSize;

  /// Graph API base URL, including the version.
  String url = '$graphApiBaseUrl/$defaultGraphApiVersion/';

  /// Sets the Graph API version, for example `v27.0`.
  ///
  /// Throws [ArgumentError] when [version] is not a valid version string.
  void setVersion(String version) {
    final normalized = version.trim();
    if (!RegExp(r'^v\d+\.\d+$').hasMatch(normalized)) {
      throw ArgumentError.value(
        version,
        'version',
        'Expected a Graph API version such as v27.0',
      );
    }
    url = '$graphApiBaseUrl/$normalized/';
  }

  void _clearState() {
    response = null;
    error = null;
    errorMessage = null;
    httpCode = null;
    messageId = null;
    phoneNumber = null;
    mediaId = null;
    mediaUrl = null;
    mediaMimeType = null;
    mediaSha256 = null;
    mediaFileSize = null;
  }

  Uri _buildUri(String endpoint) {
    final value = endpoint.trim();
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return Uri.parse(value);
    }
    return Uri.parse('$url$value');
  }

  Future<WhatsAppHttpResponse> _send(
    String method,
    String endpoint,
    Map<String, String> headers,
    List<int>? body, {
    Duration? timeout,
  }) {
    return _transport.send(
      WhatsAppHttpRequest(
        method: method,
        uri: _buildUri(endpoint),
        headers: headers,
        body: body,
        timeout: timeout ?? _requestTimeout,
      ),
    );
  }

  void _parseResponse(String responseBody, int statusCode) {
    response = responseBody;
    httpCode = statusCode;
    error = null;
    errorMessage = null;

    if (responseBody.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(responseBody);
        if (decoded is Map<String, dynamic>) {
          final errorData = decoded['error'];
          if (errorData is Map) {
            error = errorData['type']?.toString() ?? 'API Error';
            errorMessage =
                errorData['message']?.toString() ?? 'Unknown API error';
          }

          final messages = decoded['messages'];
          if (messages is List &&
              messages.isNotEmpty &&
              messages.first is Map) {
            messageId = (messages.first as Map)['id']?.toString();
          }

          final contacts = decoded['contacts'];
          if (contacts is List &&
              contacts.isNotEmpty &&
              contacts.first is Map) {
            final contact = contacts.first as Map;
            phoneNumber =
                contact['input']?.toString() ?? contact['wa_id']?.toString();
          }

          final input = decoded['input'];
          if (phoneNumber == null &&
              input is List &&
              input.isNotEmpty &&
              input.first is Map) {
            phoneNumber = (input.first as Map)['to']?.toString();
          }

          mediaId ??= decoded['id']?.toString();
          mediaUrl ??= decoded['url']?.toString();
          mediaMimeType ??= decoded['mime_type']?.toString();
          mediaSha256 ??= decoded['sha256']?.toString();
          mediaFileSize ??= decoded['file_size']?.toString();
        } else {
          error = 'Parse Error';
          errorMessage =
              'Expected a JSON object but received a different value.';
        }
      } on FormatException catch (exception) {
        error = 'Parse Error';
        errorMessage = 'Failed to parse response: $exception';
      } catch (exception) {
        error = 'Parse Error';
        errorMessage = 'Failed to parse response: $exception';
      }
    }

    if (statusCode >= 400 && error == null) {
      error = 'HTTP Error';
      errorMessage ??= 'HTTP $statusCode error';
    }
  }

  /// Performs a JSON `POST` request and returns the raw response.
  Future<WhatsAppHttpResponse> postWithResponse(
    String endpoint,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) async {
    _clearState();
    final response = await _send(
      'POST',
      endpoint,
      headers,
      body == null ? null : utf8.encode(jsonEncode(body)),
    );
    _parseResponse(response.body, response.statusCode);
    return response;
  }

  /// Performs an `application/x-www-form-urlencoded` `POST` request.
  Future<WhatsAppHttpResponse> postFormWithResponse(
    String endpoint,
    Map<String, String> headers,
    Map<String, String> body,
  ) async {
    _clearState();
    final encoded = body.entries
        .map(
          (entry) => '${Uri.encodeQueryComponent(entry.key)}='
              '${Uri.encodeQueryComponent(entry.value)}',
        )
        .join('&');
    final formHeaders = Map<String, String>.from(headers)
      ..['Content-Type'] = 'application/x-www-form-urlencoded';

    final response = await _send(
      'POST',
      endpoint,
      formHeaders,
      utf8.encode(encoded),
    );
    _parseResponse(response.body, response.statusCode);
    return response;
  }

  /// Performs a `GET` request.
  Future<WhatsAppHttpResponse> getWithResponse(
    String endpoint,
    Map<String, String> headers,
  ) async {
    _clearState();
    final response = await _send('GET', endpoint, headers, null);
    _parseResponse(response.body, response.statusCode);
    return response;
  }

  /// Performs a `DELETE` request with an optional JSON body.
  Future<WhatsAppHttpResponse> deleteWithResponse(
    String endpoint,
    Map<String, String> headers,
    Map<String, dynamic>? body,
  ) async {
    _clearState();
    final response = await _send(
      'DELETE',
      endpoint,
      headers,
      body == null ? null : utf8.encode(jsonEncode(body)),
    );
    _parseResponse(response.body, response.statusCode);
    return response;
  }

  /// Downloads a media URL with the access token and returns raw bytes.
  Future<WhatsAppHttpResponse> downloadWithResponse(
    String mediaUrl,
    Map<String, String> headers, {
    Duration? timeout,
  }) async {
    _clearState();
    return _send(
      'GET',
      mediaUrl,
      {...headers, 'Accept': '*/*'},
      null,
      timeout: timeout ?? _uploadTimeout,
    );
  }

  /// Uploads a media file.
  ///
  /// [file] may be a `File`, `XFile`, a file path on native platforms,
  /// `List<int>` or `Uint8List`. Bytes are required on the web.
  Future<WhatsAppHttpResponse> uploadMediaFile({
    required String phoneNumberId,
    required String accessToken,
    required dynamic file,
    required String fileType,
  }) async {
    final bytes = await _readFile(file);
    final filename = _filenameFor(file, fileType);
    return _uploadBytes(
      phoneNumberId: phoneNumberId,
      accessToken: accessToken,
      bytes: bytes,
      fileType: fileType,
      filename: filename,
    );
  }

  /// Downloads a public file and uploads it as WhatsApp media.
  Future<WhatsAppHttpResponse> uploadMediaFileByUrlWithResponse({
    required String phoneNumberId,
    required String accessToken,
    required String fileUrl,
    required String fileType,
  }) async {
    final download = await _send(
      'GET',
      fileUrl,
      const {'Accept': '*/*'},
      null,
      timeout: _uploadTimeout,
    );
    if (!download.isSuccess) {
      throw NetworkException(
        'Failed to download media from $fileUrl '
        '(HTTP ${download.statusCode}).',
      );
    }

    final resolvedType =
        fileType.trim().isEmpty ? download.contentType : fileType;
    return _uploadBytes(
      phoneNumberId: phoneNumberId,
      accessToken: accessToken,
      bytes: download.bodyBytes,
      fileType: resolvedType,
      filename: _filenameFromUrl(fileUrl, resolvedType),
    );
  }

  Future<WhatsAppHttpResponse> _uploadBytes({
    required String phoneNumberId,
    required String accessToken,
    required List<int> bytes,
    required String fileType,
    required String filename,
  }) async {
    _clearState();
    final mimeType = normalizeMimeType(fileType, filename);
    final boundary = generateMultipartBoundary();
    final body = buildMultipartBody(
      boundary: boundary,
      fields: const {'messaging_product': 'whatsapp'},
      files: [
        MultipartFilePart(
          field: 'file',
          bytes: bytes,
          filename: filename,
          contentType: mimeType,
        ),
      ],
    );

    try {
      final response = await _send(
        'POST',
        '$phoneNumberId/media',
        {
          'Authorization': 'Bearer $accessToken',
          'Content-Type': 'multipart/form-data; boundary=$boundary',
        },
        body,
        timeout: _uploadTimeout,
      );
      _parseResponse(response.body, response.statusCode);

      if (response.isSuccess && (mediaId == null || mediaId!.isEmpty)) {
        throw const JsonFormatException(
          'Media upload succeeded but the response did not contain a media id.',
        );
      }
      return response;
    } on HttpTransportException {
      rethrow;
    }
  }

  /// Legacy void variant that stores the result in [Request] fields.
  Future<void> uploadMediaFileByUrl({
    required String phoneNumberId,
    required String accessToken,
    required String fileUrl,
    required String fileType,
  }) async {
    try {
      await uploadMediaFileByUrlWithResponse(
        phoneNumberId: phoneNumberId,
        accessToken: accessToken,
        fileUrl: fileUrl,
        fileType: fileType,
      );
    } on Exception catch (exception) {
      error = 'Upload Error';
      errorMessage = 'Media upload by URL failed: $exception';
    }
  }

  /// Retrieves metadata for a media ID.
  Future<WhatsAppHttpResponse> getMediaWithResponse(
    String accessToken,
    String mediaId,
  ) async {
    _clearState();
    final response = await _send(
      'GET',
      mediaId,
      {'Authorization': 'Bearer $accessToken'},
      null,
    );
    _parseResponse(response.body, response.statusCode);
    return response;
  }

  /// Legacy void variant that stores the result in [Request] fields.
  Future<void> getMedia(String accessToken, String mediaId) async {
    try {
      await getMediaWithResponse(accessToken, mediaId);
    } on Exception catch (exception) {
      error = 'Get Media Error';
      errorMessage = 'Get media request failed: $exception';
    }
  }

  /// Deletes a media ID.
  Future<WhatsAppHttpResponse> deleteMediaWithResponse(
    String accessToken,
    String mediaId,
  ) async {
    _clearState();
    final response = await _send(
      'DELETE',
      mediaId,
      {'Authorization': 'Bearer $accessToken'},
      null,
    );
    _parseResponse(response.body, response.statusCode);
    return response;
  }

  /// Legacy void variant that stores the result in [Request] fields.
  Future<void> deleteMedia(String accessToken, String mediaId) async {
    try {
      await deleteMediaWithResponse(accessToken, mediaId);
    } on Exception catch (exception) {
      error = 'Delete Media Error';
      errorMessage = 'Delete media request failed: $exception';
    }
  }

  /// Uploads raw bytes for a resumable upload session.
  ///
  /// The WhatsApp resumable upload endpoint expects the raw file content, not
  /// a multipart body. The file offset is sent in the `file_offset` header.
  Future<WhatsAppHttpResponse> uploadBinaryFile({
    required String path,
    required String accessToken,
    dynamic file,
    required String fileUrl,
    required String fileType,
  }) async {
    _clearState();
    final List<int> bytes;
    if (fileUrl.isNotEmpty) {
      final download = await _send(
        'GET',
        fileUrl,
        const {'Accept': '*/*'},
        null,
        timeout: _uploadTimeout,
      );
      if (!download.isSuccess) {
        throw NetworkException(
          'Failed to download file from $fileUrl '
          '(HTTP ${download.statusCode}).',
        );
      }
      bytes = download.bodyBytes;
    } else {
      bytes = await _readFile(file);
    }

    final response = await _send(
      'POST',
      path,
      {
        'Authorization': 'Bearer $accessToken',
        'file_offset': '0',
        'Content-Type': 'application/octet-stream',
      },
      bytes,
      timeout: _uploadTimeout,
    );
    _parseResponse(response.body, response.statusCode);
    return response;
  }

  Future<Uint8List> _readFile(dynamic file) async {
    if (file is Uint8List) {
      return file;
    }
    if (file is List<int>) {
      return Uint8List.fromList(file);
    }
    if (file is ByteBuffer) {
      return file.asUint8List();
    }
    if (file is String) {
      if (file.isEmpty) {
        throw ArgumentError.value(file, 'file', 'File path cannot be empty.');
      }
      return readBytesFromPath(file);
    }

    try {
      final dynamic candidate = file;
      final dynamic contents = await candidate.readAsBytes();
      if (contents is List<int>) {
        return Uint8List.fromList(contents);
      }
    } catch (_) {
      // Fall through to the descriptive error below.
    }

    throw ArgumentError.value(
      file,
      'file',
      'Pass a File, XFile, file path, List<int> or Uint8List.',
    );
  }

  String? _nameOf(dynamic file) {
    if (file is String) {
      return file;
    }
    try {
      final dynamic candidate = file;
      final dynamic name = candidate.name;
      if (name is String && name.isNotEmpty) {
        return name;
      }
    } catch (_) {
      // Ignore objects without a name property.
    }
    try {
      final dynamic candidate = file;
      final dynamic path = candidate.path;
      if (path is String && path.isNotEmpty) {
        return path;
      }
    } catch (_) {
      // Ignore objects without a path property.
    }
    return null;
  }

  String _filenameFor(dynamic file, String fileType) {
    final name = _nameOf(file);
    if (name != null) {
      final base = name.split(RegExp(r'[\\/]')).last;
      if (base.contains('.')) {
        return base;
      }
    }
    final extension = extensionForMime(normalizeMimeType(fileType, ''));
    return 'upload$extension';
  }

  String _filenameFromUrl(String fileUrl, String fileType) {
    try {
      final uri = Uri.parse(fileUrl);
      final base = uri.pathSegments.isEmpty ? '' : uri.pathSegments.last;
      if (base.isNotEmpty && base.contains('.')) {
        return base;
      }
    } on FormatException {
      // Fall back to a generated name.
    }
    final extension = extensionForMime(normalizeMimeType(fileType, ''));
    return 'upload$extension';
  }

  /// Normalises a MIME type.
  ///
  /// Accepts category values such as `image`, `video`, `audio`, `document` and
  /// `sticker`, as well as category/extension pairs such as `document/pdf`.
  static String normalizeMimeType(String fileType, String filename) {
    final type = fileType.trim().toLowerCase();
    if (type.contains('/')) {
      if (type.startsWith('document/')) {
        final extension = type.split('/').last;
        return _mimeTypes[extension] ?? 'application/octet-stream';
      }
      return type;
    }

    switch (type) {
      case 'image':
        return 'image/jpeg';
      case 'video':
        return 'video/mp4';
      case 'audio':
        return 'audio/mpeg';
      case 'document':
        return 'application/pdf';
      case 'sticker':
        return 'image/webp';
    }

    final extension = _extensionOf(filename);
    return _mimeTypes[extension] ?? 'application/octet-stream';
  }

  /// Determines the MIME type from a file path or URL.
  String getAutoFileType(String filePath) {
    return _mimeTypes[_extensionOf(filePath)] ?? 'application/octet-stream';
  }

  static String _extensionOf(String path) {
    final withoutQuery = path.split('?').first.split('#').first;
    final name = withoutQuery.split(RegExp(r'[\\/]')).last.toLowerCase();
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) {
      return '';
    }
    return name.substring(dot + 1);
  }

  static const Map<String, String> _mimeTypes = {
    'aac': 'audio/aac',
    'amr': 'audio/amr',
    'avi': 'video/x-msvideo',
    'bmp': 'image/bmp',
    'doc': 'application/msword',
    'docx':
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'gif': 'image/gif',
    'jpeg': 'image/jpeg',
    'jpg': 'image/jpeg',
    'm4a': 'audio/mp4',
    'mov': 'video/quicktime',
    'mp3': 'audio/mpeg',
    'mp4': 'video/mp4',
    'ogg': 'audio/ogg',
    'pdf': 'application/pdf',
    'png': 'image/png',
    'ppt': 'application/vnd.ms-powerpoint',
    'pptx':
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'svg': 'image/svg+xml',
    '3gp': 'video/3gp',
    'txt': 'text/plain',
    'wav': 'audio/wav',
    'webm': 'video/webm',
    'webp': 'image/webp',
    'wmv': 'video/x-ms-wmv',
    'xls': 'application/vnd.ms-excel',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  };

  static const Map<String, String> _extensions = {
    'audio/aac': '.aac',
    'audio/amr': '.amr',
    'audio/mp4': '.m4a',
    'audio/mpeg': '.mp3',
    'audio/ogg': '.ogg',
    'audio/wav': '.wav',
    'image/gif': '.gif',
    'image/jpeg': '.jpg',
    'image/png': '.png',
    'image/svg+xml': '.svg',
    'image/webp': '.webp',
    'application/msword': '.doc',
    'application/pdf': '.pdf',
    'application/vnd.ms-excel': '.xls',
    'application/vnd.ms-powerpoint': '.ppt',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation':
        '.pptx',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet':
        '.xlsx',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
        '.docx',
    'text/plain': '.txt',
    'video/3gp': '.3gp',
    'video/mp4': '.mp4',
    'video/quicktime': '.mov',
    'video/webm': '.webm',
    'video/x-msvideo': '.avi',
    'video/x-ms-wmv': '.wmv',
  };

  /// Returns the file extension (including the dot) for a MIME type.
  static String extensionForMime(String mimeType) =>
      _extensions[mimeType.toLowerCase()] ?? '.bin';
}
