import 'package:test/test.dart';
import 'package:whatsapp/whatsapp.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  group('WhatsAppResponse', () {
    test('parses message and contact IDs', () {
      final response = WhatsAppResponse.fromJson(
        messagePayload(messageId: 'wamid.1', contact: '15550000000'),
      );

      expect(response.isSuccess(), isTrue);
      expect(response.getMessageId(), 'wamid.1');
      expect(response.getContactId(), '15550000000');
    });

    test('accepts success-only responses', () {
      final response = WhatsAppResponse.fromJson(successPayload());

      expect(response.isSuccess(), isTrue);
      expect(response.getMessageId(), '');
    });

    test('is not successful without both IDs', () {
      final response = WhatsAppResponse.fromJson({
        'messages': [
          {'id': 'wamid.1'}
        ],
      });

      expect(response.isSuccess(), isFalse);
    });
  });

  group('Other responses', () {
    test('WhatsAppSuccessResponse parses success', () {
      expect(
        WhatsAppSuccessResponse.fromJson(successPayload()).isSuccess(),
        isTrue,
      );
      expect(
        WhatsAppSuccessResponse.fromJson(const {}).isSuccess(),
        isFalse,
      );
    });

    test('WhatsAppMediaUploadResponse parses the media ID', () {
      final response =
          WhatsAppMediaUploadResponse.fromJson(mediaUploadPayload());

      expect(response.isSuccess(), isTrue);
      expect(response.getMediaId(), 'media-id');
    });

    test('WhatsAppMediaGetResponse parses string file sizes', () {
      final response = WhatsAppMediaGetResponse.fromJson({
        'id': 'media-id',
        'url': 'https://example.com/file',
        'mime_type': 'image/png',
        'sha256': 'hash',
        'file_size': '4321',
      });

      expect(response.getMediaFileSize(), 4321);
      expect(response.getMediaUrl(), 'https://example.com/file');
    });

    test('WhatsAppMediaDeleteResponse parses success', () {
      expect(
        WhatsAppMediaDeleteResponse.fromJson(successPayload()).isSuccess(),
        isTrue,
      );
    });

    test('WhatsAppMediaDownloadResponse exposes bytes', () {
      final response = WhatsAppMediaDownloadResponse.fromResponse(
        bytesResponse(
          const [1, 2, 3],
          contentType: 'image/png; charset=binary',
        ),
        fileName: 'file.png',
      );

      expect(response.isSuccess(), isTrue);
      expect(response.getBytes(), const [1, 2, 3]);
      expect(response.getMimeType(), 'image/png');
      expect(response.getFileName(), 'file.png');
      expect(response.getStatusCode(), 200);
      expect(response.getLength(), 3);
    });

    test('WhatsAppBlockedUsersResponse detects added and failed users', () {
      final success = WhatsAppBlockedUsersResponse.fromJson(
        blockUsersPayload(),
      );
      final failed = WhatsAppBlockedUsersResponse.fromJson({
        'block_users': {
          'failed_users': [
            {'user': '15551234567'}
          ],
        },
      });

      expect(success.isSuccess(), isTrue);
      expect(failed.isSuccess(), isFalse);
      expect(failed.isSomeSuccess(), isTrue);
    });

    test('WhatsAppGetBlockedUsersResponse parses users and cursors', () {
      final response = WhatsAppGetBlockedUsersResponse.fromJson(
        blockedUsersPayload(),
      );

      expect(response.getUsersList(), ['15551234567', '15559876543']);
      expect(response.getCursorBefore(), 'before-cursor');
      expect(response.getCursorAfter(), 'after-cursor');
    });

    test('WhatsAppBusinessAccountResponse handles list data', () {
      final response = WhatsAppBusinessAccountResponse.fromJson(
        businessProfilePayload(),
      );

      expect(response.getAbout(), 'We build things');
      expect(response.getAddress(), '1 Main Street');
      expect(response.getDescription(), 'A test business');
      expect(response.getEmail(), 'hello@example.com');
      expect(response.getProfilePictureUrl(), 'https://example.com/logo.png');
      expect(response.getVertical(), 'RETAIL');
      expect(response.getWebsites(), ['https://example.com']);
    });

    test('WhatsAppBusinessAccountResponse handles map data', () {
      final response = WhatsAppBusinessAccountResponse.fromJson({
        'data': {
          'about': 'Map data',
          'websites': <String>[],
        },
      });

      expect(response.getAbout(), 'Map data');
      expect(response.getWebsites(), isEmpty);
    });

    test('WhatsAppPhoneNumberResponse parses details', () {
      final response =
          WhatsAppPhoneNumberResponse.fromJson(phoneNumberPayload());

      expect(response.getId(), 'phone-number-id');
      expect(response.getDisplayPhoneNumber(), '+1 555 000 1111');
      expect(response.getVerifiedName(), 'Test Business');
      expect(response.getQualityRating(), 'GREEN');
      expect(response.getPlatformType(), 'CLOUD_API');
      expect(response.getCodeVerificationStatus(), 'VERIFIED');
      expect(response.getNameStatus(), 'APPROVED');
      expect(response.isOfficialBusinessAccount(), isTrue);
      expect(response.getThroughput(), {'level': 'STANDARD'});
      expect(response.getWebhookConfiguration(), {'application': 'whatsapp'});
    });

    test('WhatsAppResumableUploadResponse parses string offsets', () {
      final response = WhatsAppResumableUploadResponse.fromJson({
        'id': 'upload-id',
        'h': 'hash',
        'file_offset': '128',
      });

      expect(response.getId(), 'upload-id');
      expect(response.getH(), 'hash');
      expect(response.getFileOffset(), 128);
      expect(response.isSuccess(), isTrue);
    });

    test('base response exposes error helpers', () {
      final response = WhatsAppSuccessResponse(
        success: false,
        fullResponse: errorPayload(
          code: 100,
          message: 'Bad parameter',
          subcode: 2494010,
        ),
      );

      expect(response.getErrorMessage(), 'Bad parameter');
      expect(response.getErrorCode(), 100);
      expect(response.getErrorSubcode(), 2494010);
      expect(response.getErrorType(), 'OAuthException');
      expect(response.getFbtraceId(), 'trace-id');
    });
  });
}
