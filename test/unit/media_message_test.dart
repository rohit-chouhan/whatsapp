import 'package:test/test.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  group('Media messages', () {
    test('sendImageById sends an image id and caption', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendImageById(
        phoneNumber: '15551234567',
        imageId: 'image-id',
        caption: 'A caption',
      );

      expect(harness.lastBody['type'], 'image');
      expect(harness.lastBody['image'], {
        'id': 'image-id',
        'caption': 'A caption',
      });
    });

    test('sendImageByUrl sends a link', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendImageByUrl(
        phoneNumber: '15551234567',
        imageUrl: 'https://example.com/image.jpg',
      );

      expect(harness.lastBody['image'], {
        'link': 'https://example.com/image.jpg',
      });
    });

    test('sendAudioById and sendAudioByUrl', () async {
      final idHarness = ApiHarness()..respondJson(messagePayload());
      await idHarness.whatsapp.sendAudioById(
        phoneNumber: '15551234567',
        audioId: 'audio-id',
      );
      expect(idHarness.lastBody['type'], 'audio');
      expect(idHarness.lastBody['audio'], {'id': 'audio-id'});

      final urlHarness = ApiHarness()..respondJson(messagePayload());
      await urlHarness.whatsapp.sendAudioByUrl(
        phoneNumber: '15551234567',
        audioUrl: 'https://example.com/audio.mp3',
      );
      expect(urlHarness.lastBody['audio'], {
        'link': 'https://example.com/audio.mp3',
      });
    });

    test('sendDocumentById includes caption and filename', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendDocumentById(
        phoneNumber: '15551234567',
        documentId: 'document-id',
        caption: 'Invoice',
        filename: 'invoice.pdf',
      );

      expect(harness.lastBody['type'], 'document');
      expect(harness.lastBody['document'], {
        'id': 'document-id',
        'caption': 'Invoice',
        'filename': 'invoice.pdf',
      });
    });

    test('sendDocumentByUrl includes caption and filename', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendDocumentByUrl(
        phoneNumber: '15551234567',
        documentUrl: 'https://example.com/invoice.pdf',
        caption: 'Invoice',
        filename: 'invoice.pdf',
      );

      expect(harness.lastBody['document'], {
        'link': 'https://example.com/invoice.pdf',
        'caption': 'Invoice',
        'filename': 'invoice.pdf',
      });
    });

    test('sendVideoById and sendVideoByUrl', () async {
      final idHarness = ApiHarness()..respondJson(messagePayload());
      await idHarness.whatsapp.sendVideoById(
        phoneNumber: '15551234567',
        videoId: 'video-id',
        caption: 'Clip',
      );
      expect(idHarness.lastBody['video'], {
        'id': 'video-id',
        'caption': 'Clip',
      });

      final urlHarness = ApiHarness()..respondJson(messagePayload());
      await urlHarness.whatsapp.sendVideoByUrl(
        phoneNumber: '15551234567',
        videoUrl: 'https://example.com/video.mp4',
        caption: 'Clip',
      );
      expect(urlHarness.lastBody['video'], {
        'link': 'https://example.com/video.mp4',
        'caption': 'Clip',
      });
    });

    test('sendSticker and sendStickerByUrl', () async {
      final idHarness = ApiHarness()..respondJson(messagePayload());
      await idHarness.whatsapp.sendSticker(
        phoneNumber: '15551234567',
        stickerId: 'sticker-id',
      );
      expect(idHarness.lastBody['sticker'], {'id': 'sticker-id'});

      final urlHarness = ApiHarness()..respondJson(messagePayload());
      await urlHarness.whatsapp.sendStickerByUrl(
        phoneNumber: '15551234567',
        stickerUrl: 'https://example.com/sticker.webp',
      );
      expect(urlHarness.lastBody['sticker'], {
        'link': 'https://example.com/sticker.webp',
      });
    });
  });
}
