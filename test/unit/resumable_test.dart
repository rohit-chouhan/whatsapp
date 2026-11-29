import 'package:test/test.dart';
import 'package:whatsapp/whatsapp.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  group('ResumableService', () {
    test('createResumableUploadSession sends query parameters', () async {
      final harness = ApiHarness();
      harness.respondJson(resumableSessionPayload());

      final result = await harness.whatsapp.createResumableUploadSession(
        fileLength: 210915,
        fileType: 'image/png',
        fileName: 'sample.png',
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getId(), 'upload-id');
      expect(result.getH(), 'upload-hash');
      expect(result.getFileOffset(), 0);

      final uri = harness.lastRequest.uri;
      expect(uri.path, '/v27.0/app/uploads');
      expect(uri.queryParameters['file_length'], '210915');
      expect(uri.queryParameters['file_type'], 'image/png');
      expect(uri.queryParameters['file_name'], 'sample.png');
      expect(harness.lastRequest.method, 'POST');
    });

    test('getResumableUploadSession reads the upload status', () async {
      final harness = ApiHarness();
      harness.respondJson({
        'id': 'upload-id',
        'h': 'hash',
        'file_offset': 42,
      });

      final result = await harness.whatsapp.getResumableUploadSession(
        uploadId: 'upload-id',
      );

      expect(result.getFileOffset(), 42);
      expect(
        harness.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/upload-id',
      );
    });

    test('uploadResumableFile sends the raw file bytes', () async {
      final harness = ApiHarness();
      harness.respondJson(resumableSessionPayload());

      await harness.whatsapp.uploadResumableFile(
        uploadId: 'upload-id',
        file: const [1, 2, 3],
        fileType: 'image/png',
      );

      expect(harness.lastRequest.method, 'POST');
      expect(harness.lastRequest.body, const [1, 2, 3]);
      expect(harness.lastRequest.headers['file_offset'], '0');
      expect(
        harness.lastRequest.headers['Content-Type'],
        'application/octet-stream',
      );
    });

    test('uploadResumableFileByUrl downloads then uploads', () async {
      final harness = ApiHarness();
      harness.respondBytes(const [7, 8], contentType: 'image/png');
      harness.respondJson(resumableSessionPayload());

      await harness.whatsapp.uploadResumableFileByUrl(
        uploadId: 'upload-id',
        fileUrl: 'https://example.com/file.png',
        fileType: 'image/png',
      );

      expect(harness.transport.requests.length, 2);
      expect(harness.transport.requests.first.method, 'GET');
      expect(harness.lastRequest.body, const [7, 8]);
    });

    test('createUploadResumableFile creates and uploads a session', () async {
      final harness = ApiHarness();
      harness.respondJson(resumableSessionPayload());
      harness.respondJson(resumableSessionPayload());

      await harness.whatsapp.createUploadResumableFile(
        fileLength: 3,
        file: const [1, 2, 3],
        fileType: 'image/png',
        fileName: 'file.png',
      );

      expect(harness.transport.requests.length, 2);
      expect(
        harness.transport.requests.first.uri.path,
        '/v27.0/app/uploads',
      );
      expect(
        harness.transport.requests.last.uri.path,
        '/v27.0/upload-id',
      );
      expect(harness.transport.requests.last.body, const [1, 2, 3]);
    });

    test('createUploadResumableFile supports URL sources', () async {
      final harness = ApiHarness();
      harness.respondJson(resumableSessionPayload());
      harness.respondBytes(const [4, 4], contentType: 'image/png');
      harness.respondJson(resumableSessionPayload());

      await harness.whatsapp.createUploadResumableFile(
        fileLength: 2,
        fileUrl: 'https://example.com/file.png',
        fileType: 'image/png',
      );

      expect(harness.transport.requests.length, 3);
      expect(harness.lastRequest.body, const [4, 4]);
    });

    test('createUploadResumableFile fails without a session id', () async {
      final harness = ApiHarness();
      harness.respondJson({'file_offset': 0});

      await expectLater(
        harness.whatsapp.createUploadResumableFile(
          fileLength: 1,
          file: const [1],
          fileType: 'image/png',
        ),
        throwsA(isA<WhatsAppException>()),
      );
    });
  });
}
