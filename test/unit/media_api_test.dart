import 'package:test/test.dart';
import 'package:whatsapp/whatsapp.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

class _FakeFile {
  const _FakeFile(this.name);

  final String name;

  Future<List<int>> readAsBytes() async => [4, 5, 6];
}

void main() {
  group('MediaService', () {
    test('uploadMediaFile uploads bytes and returns the media id', () async {
      final harness = ApiHarness();
      harness.respondJson(mediaUploadPayload());

      final result = await harness.whatsapp.uploadMediaFile(
        file: const [1, 2, 3],
        fileType: 'image/png',
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getMediaId(), 'media-id');
      expect(
        harness.lastRequest.headers['Content-Type'],
        startsWith('multipart/form-data; boundary='),
      );
      expect(harness.lastBodyText, contains('filename="upload.png"'));
    });

    test('uploadMediaFile supports File-like objects', () async {
      final harness = ApiHarness();
      harness.respondJson(mediaUploadPayload());

      await harness.whatsapp.uploadMediaFile(
        file: const _FakeFile('custom.webp'),
        fileType: 'sticker',
      );

      expect(harness.lastBodyText, contains('filename="custom.webp"'));
      expect(harness.lastBodyText, contains('Content-Type: image/webp'));
    });

    test('uploadMediaFileByUrl infers the type from the download', () async {
      final harness = ApiHarness();
      harness.respondBytes(
        const [8, 8, 8],
        contentType: 'image/jpeg',
      );
      harness.respondJson(mediaUploadPayload(mediaId: 'remote-media'));

      final result = await harness.whatsapp.mediaService.uploadMediaFileByUrl(
        'https://example.com/photo.jpg',
        null,
      );

      expect(result.getMediaId(), 'remote-media');
      expect(harness.transport.requests.length, 2);
      expect(harness.lastBodyText, contains('filename="photo.jpg"'));
      expect(harness.lastBodyText, contains('Content-Type: image/jpeg'));
    });

    test('uploadMediaFileByUrl rejects an empty URL', () async {
      final harness = ApiHarness();

      await expectLater(
        harness.whatsapp.uploadMediaFileByUrl(
          fileUrl: ' ',
          fileType: 'image/png',
        ),
        throwsArgumentError,
      );
    });

    test('getMedia returns metadata', () async {
      final harness = ApiHarness();
      harness.respondJson(mediaPayload());

      final result = await harness.whatsapp.getMedia(mediaId: 'media-id');

      expect(result.getMediaId(), 'media-id');
      expect(result.getMediaUrl(), contains('lookaside'));
      expect(result.getMediaMimeType(), 'image/jpeg');
      expect(result.getMediaFileSize(), 1234);
      expect(harness.lastRequest.method, 'GET');
    });

    test('getMedia rejects an empty media id', () async {
      final harness = ApiHarness();

      await expectLater(
        harness.whatsapp.getMedia(mediaId: ''),
        throwsArgumentError,
      );
    });

    test('deleteMedia deletes the media', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      final result = await harness.whatsapp.deleteMedia(mediaId: 'media-id');

      expect(result.isSuccess(), isTrue);
      expect(harness.lastRequest.method, 'DELETE');
      expect(
        harness.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/media-id',
      );
    });

    test('downloadMedia returns bytes and MIME type', () async {
      final harness = ApiHarness();
      harness.respondBytes(
        const [1, 2, 3, 4],
        contentType: 'image/jpeg',
      );

      final result = await harness.whatsapp.downloadMedia(
        mediaUrl: 'https://lookaside.fbsbx.com/file.jpg',
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getBytes(), const [1, 2, 3, 4]);
      expect(result.getBytesCopy(), const [1, 2, 3, 4]);
      expect(result.getMimeType(), 'image/jpeg');
      expect(result.getFileName(), 'file.jpg');
      expect(result.getLength(), 4);
    });

    test('downloadMediaById retrieves a URL then downloads', () async {
      final harness = ApiHarness();
      harness.respondJson(mediaPayload());
      harness.respondBytes(
        const [5, 6],
        contentType: 'image/jpeg',
      );

      final result = await harness.whatsapp.downloadMediaById(
        mediaId: 'media-id',
      );

      expect(result.getBytes(), const [5, 6]);
      expect(harness.transport.requests.length, 2);
      expect(harness.transport.requests.first.method, 'GET');
      expect(harness.transport.requests.last.method, 'GET');
    });

    test('downloadMedia throws for HTTP errors', () async {
      final harness = ApiHarness();
      harness.respondBytes(const [], statusCode: 404);

      await expectLater(
        harness.whatsapp.downloadMedia(
          mediaUrl: 'https://lookaside.fbsbx.com/expired',
        ),
        throwsA(isA<WhatsAppException>()),
      );
    });
  });
}
