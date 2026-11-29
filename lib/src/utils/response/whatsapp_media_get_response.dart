import 'whatsapp_base_response.dart';

class WhatsAppMediaGetResponse extends WhatsAppBaseResponse {
  final String _id;
  final String _url;
  final String _mimeType;
  final String _sha256;
  final int _fileSize;

  /// Creates a [WhatsAppMediaGetResponse] instance.
  WhatsAppMediaGetResponse({
    required String id,
    required String url,
    required String mimeType,
    required String sha256,
    required int fileSize,
    required Map<String, dynamic> fullResponse,
  })  : _id = id,
        _url = url,
        _mimeType = mimeType,
        _sha256 = sha256,
        _fileSize = fileSize,
        super(fullResponse);

  /// Factory constructor to create a [WhatsAppMediaGetResponse] from a JSON map.
  factory WhatsAppMediaGetResponse.fromJson(Map<String, dynamic> json) {
    final rawSize = json['file_size'];
    final fileSize = rawSize is num
        ? rawSize.toInt()
        : int.tryParse(rawSize?.toString() ?? '') ?? 0;

    return WhatsAppMediaGetResponse(
      id: json['id']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      mimeType: json['mime_type']?.toString() ?? '',
      sha256: json['sha256']?.toString() ?? '',
      fileSize: fileSize,
      fullResponse: json,
    );
  }

  /// Gets the WhatsApp ID of the media.
  String getMediaId() {
    return _id;
  }

  /// Gets the full URL of the media.
  String getMediaUrl() {
    return _url;
  }

  String getMediaMimeType() {
    return _mimeType;
  }

  String getMediaSha256() {
    return _sha256;
  }

  int getMediaFileSize() {
    return _fileSize;
  }

  /// Checks if the media information was retrieved successfully.
  @override
  bool isSuccess() {
    return _id.isNotEmpty;
  }
}
