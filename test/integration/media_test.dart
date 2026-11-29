import 'package:test/test.dart';

import 'integration_config.dart';

void main() {
  final config = IntegrationConfig.load();
  late String mediaId;

  group('Live media API', () {
    test('uploadMediaFileByUrl uploads an image', () async {
      final result = await config.whatsapp.uploadMediaFileByUrl(
        fileUrl:
            'https://raw.githack.com/rohit-chouhan/whatsapp/main/sample_files/sample.png',
        fileType: 'image/png',
      );

      expect(result.isSuccess(), isTrue);
      mediaId = result.getMediaId();
      expect(mediaId, isNotEmpty);
    });

    test('getMedia retrieves metadata', () async {
      final result = await config.whatsapp.getMedia(mediaId: mediaId);

      expect(result.isSuccess(), isTrue);
      expect(result.getMediaUrl(), isNotEmpty);
      expect(result.getMediaMimeType(), isNotEmpty);
      expect(result.getMediaFileSize(), greaterThan(0));
    });

    test('downloadMediaById downloads the bytes', () async {
      final result = await config.whatsapp.downloadMediaById(mediaId: mediaId);

      expect(result.isSuccess(), isTrue);
      expect(result.getLength(), greaterThan(0));
      expect(result.getBytes(), isNotEmpty);
    });

    test('deleteMedia removes the media', () async {
      final result = await config.whatsapp.deleteMedia(mediaId: mediaId);

      expect(result.isSuccess(), isTrue);
    });
  }, skip: config.skipReason);
}
