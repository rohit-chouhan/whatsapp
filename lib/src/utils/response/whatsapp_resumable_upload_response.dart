import 'whatsapp_base_response.dart';

class WhatsAppResumableUploadResponse extends WhatsAppBaseResponse {
  final String _id;
  final String _h;
  final int _fileOffset;

  /// Creates a [WhatsAppResumableUploadResponse] instance.
  WhatsAppResumableUploadResponse({
    required String id,
    required String h,
    required int fileOffset,
    required Map<String, dynamic> fullResponse,
  })  : _id = id,
        _h = h,
        _fileOffset = fileOffset,
        super(fullResponse);

  /// Factory constructor to create a [WhatsAppResumableUploadResponse] from a
  /// JSON map.
  factory WhatsAppResumableUploadResponse.fromJson(Map<String, dynamic> json) {
    final rawOffset = json['file_offset'];
    final fileOffset = rawOffset is num
        ? rawOffset.toInt()
        : int.tryParse(rawOffset?.toString() ?? '') ?? 0;

    return WhatsAppResumableUploadResponse(
      id: json['id']?.toString() ?? '',
      h: json['h']?.toString() ?? '',
      fileOffset: fileOffset,
      fullResponse: json,
    );
  }

  /// Gets the resumable upload ID.
  String getId() {
    return _id;
  }

  /// Gets the resumable upload hash (`h`).
  String getH() {
    return _h;
  }

  /// Gets the current file offset in bytes.
  int getFileOffset() {
    return _fileOffset;
  }

  /// Checks if the operation was successful.
  @override
  bool isSuccess() {
    return _id.isNotEmpty || _h.isNotEmpty;
  }
}
