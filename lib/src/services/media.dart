import 'package:whatsapp/src/services/base_service.dart';
import 'package:whatsapp/src/utils/exception.dart';
import 'package:whatsapp/src/utils/http/http.dart';
import 'package:whatsapp/src/utils/response/whatsapp_media_delete_response.dart';
import 'package:whatsapp/src/utils/response/whatsapp_media_download_response.dart';
import 'package:whatsapp/src/utils/response/whatsapp_media_get_response.dart';
import 'package:whatsapp/src/utils/response/whatsapp_media_upload_response.dart';

class MediaService extends BaseService {
  MediaService(super.accessToken, super.fromNumberId, super.request);

  Future<WhatsAppMediaUploadResponse> uploadMediaFile(
      dynamic file, String fileType) async {
    return executeApiCall(
      () => request.uploadMediaFile(
          accessToken: accessToken,
          phoneNumberId: fromNumberId,
          file: file,
          fileType: fileType),
      (json) => WhatsAppMediaUploadResponse.fromJson(json),
    );
  }

  Future<WhatsAppMediaUploadResponse> uploadMediaFileByUrl(
      String fileUrl, String? fileType) async {
    if (fileUrl.trim().isEmpty) {
      throw ArgumentError.value(
        fileUrl,
        'fileUrl',
        'A public file URL is required.',
      );
    }

    return executeApiCall(
      () => request.uploadMediaFileByUrlWithResponse(
          accessToken: accessToken,
          phoneNumberId: fromNumberId,
          fileUrl: fileUrl,
          fileType: fileType ?? ''),
      (json) => WhatsAppMediaUploadResponse.fromJson(json),
    );
  }

  Future<WhatsAppMediaGetResponse> getMedia(String mediaId) async {
    if (mediaId.trim().isEmpty) {
      throw ArgumentError.value(mediaId, 'mediaId', 'A media ID is required.');
    }
    return executeApiCall(
      () => request.getMediaWithResponse(accessToken, mediaId),
      (json) => WhatsAppMediaGetResponse.fromJson(json),
    );
  }

  Future<WhatsAppMediaDeleteResponse> deleteMedia(String mediaId) async {
    if (mediaId.trim().isEmpty) {
      throw ArgumentError.value(mediaId, 'mediaId', 'A media ID is required.');
    }
    return executeApiCall(
      () => request.deleteMediaWithResponse(accessToken, mediaId),
      (json) => WhatsAppMediaDeleteResponse.fromJson(json),
    );
  }

  /// Downloads the binary content of a media URL.
  ///
  /// Media URLs expire five minutes after they are issued. Request a fresh URL
  /// with [getMedia] when a download fails with HTTP 404.
  Future<WhatsAppMediaDownloadResponse> downloadMedia(String mediaUrl) async {
    final value = mediaUrl.trim();
    if (value.isEmpty) {
      throw ArgumentError.value(
        mediaUrl,
        'mediaUrl',
        'A media URL is required.',
      );
    }

    try {
      final response = await request.downloadWithResponse(value, headers);
      if (!response.isSuccess) {
        throw WhatsAppException(
          'Failed to download media (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }
      return WhatsAppMediaDownloadResponse.fromResponse(
        response,
        fileName: _fileNameFromUrl(value),
      );
    } on HttpTransportException catch (exception) {
      throw NetworkException(exception.message, exception.cause);
    }
  }

  /// Retrieves a fresh media URL and downloads the file content.
  Future<WhatsAppMediaDownloadResponse> downloadMediaById(
      String mediaId) async {
    final media = await getMedia(mediaId);
    if (!media.isSuccess() || media.getMediaUrl().isEmpty) {
      throw WhatsAppException(
        'The API did not return a download URL for media $mediaId.',
        details: media.getFullResponse(),
      );
    }
    return downloadMedia(media.getMediaUrl());
  }

  String _fileNameFromUrl(String value) {
    try {
      final segments = Uri.parse(value).pathSegments;
      return segments.isEmpty ? '' : segments.last;
    } on FormatException {
      return '';
    }
  }
}
