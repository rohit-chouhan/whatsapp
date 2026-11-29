import 'package:test/test.dart';
import 'package:whatsapp/whatsapp.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  late FakeTransport transport;
  late Request request;

  setUp(() {
    transport = FakeTransport();
    request = Request(transport: transport);
  });

  group('Request configuration', () {
    test('uses the latest Graph API version by default', () {
      expect(request.url, 'https://graph.facebook.com/v27.0/');
    });

    test('setVersion updates the base URL', () {
      request.setVersion('v25.0');
      expect(request.url, 'https://graph.facebook.com/v25.0/');
    });

    test('setVersion rejects malformed versions', () {
      expect(() => request.setVersion('27'), throwsArgumentError);
      expect(() => request.setVersion('v27'), throwsArgumentError);
      expect(() => request.setVersion('v27.0/extra'), throwsArgumentError);
    });

    test('the constructor validates the API version', () {
      expect(
        () => Request(transport: transport, apiVersion: 'latest'),
        throwsArgumentError,
      );
    });

    test('uses configurable timeouts', () {
      final custom = Request(
        transport: transport,
        requestTimeout: const Duration(seconds: 5),
        uploadTimeout: const Duration(minutes: 2),
      );
      transport.enqueueJson(messagePayload());
      custom.postWithResponse('/messages', const {}, const {});
      expect(transport.lastRequest.timeout, const Duration(seconds: 5));
    });
  });

  group('Request bodies and headers', () {
    test('postWithResponse sends JSON with headers', () async {
      transport.enqueueJson(messagePayload());

      final response = await request.postWithResponse(
        'phone-number-id/messages',
        const {
          'Authorization': 'Bearer token',
          'Content-Type': 'application/json',
        },
        const {'hello': 'world'},
      );

      expect(response.isSuccess, isTrue);
      expect(transport.lastRequest.method, 'POST');
      expect(
        transport.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-number-id/messages',
      );
      expect(transport.lastRequest.headers['Authorization'], 'Bearer token');
      expect(transport.lastBodyJson, {'hello': 'world'});
      expect(request.httpCode, 200);
      expect(request.messageId, 'wamid.TEST');
      expect(request.phoneNumber, '15551234567');
    });

    test('postWithResponse can send an empty body', () async {
      transport.enqueueJson(successPayload());

      await request.postWithResponse(
          'phone-number-id/register', const {}, null);

      expect(transport.lastRequest.body, isNull);
    });

    test('postFormWithResponse encodes form fields', () async {
      transport.enqueueJson(successPayload());

      await request.postFormWithResponse(
        'phone-number-id/request_code',
        const {'Authorization': 'Bearer token'},
        const {'code_method': 'SMS', 'language': 'en_US'},
      );

      expect(
        transport.lastRequest.headers['Content-Type'],
        'application/x-www-form-urlencoded',
      );
      expect(
        transport.lastBodyText,
        'code_method=SMS&language=en_US',
      );
    });

    test('getWithResponse sends GET requests', () async {
      transport.enqueueJson(blockedUsersPayload());

      await request.getWithResponse(
        'phone-number-id/block_users?limit=2',
        const {'Authorization': 'Bearer token'},
      );

      expect(transport.lastRequest.method, 'GET');
      expect(
        transport.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-number-id/block_users?limit=2',
      );
    });

    test('deleteWithResponse sends a JSON body', () async {
      transport.enqueueJson({'success': true});

      await request.deleteWithResponse(
        'phone-number-id/block_users',
        const {'Authorization': 'Bearer token'},
        const {'messaging_product': 'whatsapp'},
      );

      expect(transport.lastRequest.method, 'DELETE');
      expect(
        transport.lastBodyJson,
        {'messaging_product': 'whatsapp'},
      );
    });

    test('parses API errors without throwing', () async {
      transport.enqueueJson(
        errorPayload(code: 100, message: 'Bad request'),
        statusCode: 400,
      );

      await request.postWithResponse('phone-number-id/messages', const {}, {});

      expect(request.httpCode, 400);
      expect(request.error, 'OAuthException');
      expect(request.errorMessage, 'Bad request');
    });

    test('reports non-JSON responses as parse errors', () async {
      transport.enqueue(textResponse('<html>oops</html>', statusCode: 502));

      await request.getWithResponse('anything', const {});

      expect(request.httpCode, 502);
      expect(request.error, 'Parse Error');
      expect(request.errorMessage, contains('Failed to parse response'));
    });
  });

  group('Media requests', () {
    test('uploadMediaFile sends multipart form data', () async {
      transport.enqueueJson(mediaUploadPayload());

      final response = await request.uploadMediaFile(
        phoneNumberId: 'phone-number-id',
        accessToken: 'token',
        file: const [1, 2, 3],
        fileType: 'image/png',
      );

      expect(response.isSuccess, isTrue);
      expect(request.mediaId, 'media-id');
      expect(transport.lastRequest.method, 'POST');
      expect(
        transport.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-number-id/media',
      );
      final contentType = transport.lastRequest.headers['Content-Type'] ?? '';
      expect(contentType, startsWith('multipart/form-data; boundary='));
      expect(transport.lastRequest.headers['Authorization'], 'Bearer token');

      final body = transport.lastBodyText;
      expect(body, contains('name="messaging_product"'));
      expect(body, contains('whatsapp'));
      expect(body, contains('filename="upload.png"'));
      expect(body, contains('Content-Type: image/png'));
    });

    test('uploadMediaFileByUrl downloads then uploads', () async {
      transport.enqueueBytes(
        const [9, 9, 9],
        contentType: 'image/png',
      );
      transport.enqueueJson(mediaUploadPayload(mediaId: 'media-2'));

      final response = await request.uploadMediaFileByUrlWithResponse(
        phoneNumberId: 'phone-number-id',
        accessToken: 'token',
        fileUrl: 'https://example.com/assets/remote.png',
        fileType: '',
      );

      expect(response.isSuccess, isTrue);
      expect(transport.requests.length, 2);
      expect(transport.requests.first.method, 'GET');
      expect(transport.requests.first.uri.host, 'example.com');
      expect(request.mediaId, 'media-2');
      expect(transport.lastBodyText, contains('filename="remote.png"'));
      expect(transport.lastBodyText, contains('Content-Type: image/png'));
    });

    test('uploadMediaFileByUrl rejects downloads that fail', () async {
      transport.enqueueBytes(const [], statusCode: 404);

      await expectLater(
        request.uploadMediaFileByUrlWithResponse(
          phoneNumberId: 'phone-number-id',
          accessToken: 'token',
          fileUrl: 'https://example.com/missing.png',
          fileType: 'image/png',
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('uploadMediaFile requires a media id in the response', () async {
      transport.enqueueJson(const {});

      await expectLater(
        request.uploadMediaFile(
          phoneNumberId: 'phone-number-id',
          accessToken: 'token',
          file: const [1],
          fileType: 'image/png',
        ),
        throwsA(isA<JsonFormatException>()),
      );
    });

    test('getMediaWithResponse and deleteMediaWithResponse', () async {
      transport.enqueueJson(mediaPayload());
      transport.enqueueJson(successPayload());

      await request.getMediaWithResponse('token', 'media-id');
      expect(transport.lastRequest.method, 'GET');
      expect(request.mediaUrl, contains('lookaside'));

      await request.deleteMediaWithResponse('token', 'media-id');
      expect(transport.lastRequest.method, 'DELETE');
    });

    test('downloadWithResponse returns binary bytes', () async {
      transport.enqueueBytes(
        const [1, 2, 3, 4],
        contentType: 'image/jpeg',
      );

      final response = await request.downloadWithResponse(
        'https://lookaside.fbsbx.com/file',
        const {'Authorization': 'Bearer token'},
      );

      expect(response.statusCode, 200);
      expect(response.bodyBytes, const [1, 2, 3, 4]);
      expect(response.contentType, 'image/jpeg');
      expect(transport.lastRequest.headers['Accept'], '*/*');
    });

    test('uploadBinaryFile sends raw bytes with a file offset', () async {
      transport.enqueueJson(resumableSessionPayload());

      await request.uploadBinaryFile(
        path: 'upload-id',
        accessToken: 'token',
        file: const [5, 6, 7],
        fileUrl: '',
        fileType: 'image/png',
      );

      expect(transport.lastRequest.method, 'POST');
      expect(transport.lastRequest.headers['file_offset'], '0');
      expect(
        transport.lastRequest.headers['Content-Type'],
        'application/octet-stream',
      );
      expect(transport.lastRequest.body, const [5, 6, 7]);
    });
  });

  group('MIME type detection', () {
    test('detects common file types', () {
      expect(request.getAutoFileType('photo.png'), 'image/png');
      expect(request.getAutoFileType('clip.mp4'), 'video/mp4');
      expect(request.getAutoFileType('voice.mp3'), 'audio/mpeg');
      expect(request.getAutoFileType('doc.pdf'), 'application/pdf');
    });

    test('handles query strings and URL fragments', () {
      expect(
        request.getAutoFileType('https://example.com/a.png?token=1'),
        'image/png',
      );
      expect(
        request.getAutoFileType('https://example.com/a.webp#preview'),
        'image/webp',
      );
    });

    test('falls back to octet-stream', () {
      expect(
          request.getAutoFileType('file.unknown'), 'application/octet-stream');
      expect(
          request.getAutoFileType('no-extension'), 'application/octet-stream');
    });

    test('normalises categories and document extensions', () {
      expect(Request.normalizeMimeType('image', 'x'), 'image/jpeg');
      expect(Request.normalizeMimeType('video', 'x'), 'video/mp4');
      expect(
        Request.normalizeMimeType('document/pdf', 'x'),
        'application/pdf',
      );
      expect(
        Request.normalizeMimeType('', 'invoice.xlsx'),
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
    });
  });
}
