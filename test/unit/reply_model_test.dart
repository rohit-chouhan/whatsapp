import 'package:test/test.dart';
import 'package:whatsapp/whatsapp.dart';

void main() {
  group('Reply model', () {
    final reply = Reply();

    test('builds text replies', () {
      expect(reply.text('Hello'), {
        'type': 'text',
        'text': {'body': 'Hello'},
      });
      expect(reply.text('Hello', previewUrl: true), {
        'type': 'text',
        'text': {'body': 'Hello', 'preview_url': true},
      });
    });

    test('builds media replies by id and URL', () {
      expect(reply.imageById('image-id'), {
        'type': 'image',
        'image': {'id': 'image-id'},
      });
      expect(reply.imageByUrl('https://example.com/a.png'), {
        'type': 'image',
        'image': {'link': 'https://example.com/a.png'},
      });
      expect(reply.audioById('audio-id'), {
        'type': 'audio',
        'audio': {'id': 'audio-id'},
      });
      expect(reply.audioByUrl('https://example.com/a.mp3'), {
        'type': 'audio',
        'audio': {'link': 'https://example.com/a.mp3'},
      });
      expect(reply.videoById('video-id'), {
        'type': 'video',
        'video': {'id': 'video-id'},
      });
      expect(reply.videoByUrl('https://example.com/a.mp4'), {
        'type': 'video',
        'video': {'link': 'https://example.com/a.mp4'},
      });
      expect(reply.documentById('document-id'), {
        'type': 'document',
        'document': {'id': 'document-id'},
      });
      expect(reply.documentByUrl('https://example.com/a.pdf'), {
        'type': 'document',
        'document': {'link': 'https://example.com/a.pdf'},
      });
    });

    test('builds sticker replies', () {
      expect(reply.stickerById('sticker-id'), {
        'type': 'sticker',
        'sticker': {'id': 'sticker-id'},
      });
      expect(reply.stickerByUrl('https://example.com/a.webp'), {
        'type': 'sticker',
        'sticker': {'link': 'https://example.com/a.webp'},
      });
    });

    test('builds location replies', () {
      expect(reply.location(1.25, 2.5), {
        'type': 'location',
        'location': {
          'latitude': 1.25,
          'longitude': 2.5,
        },
      });
      expect(
        reply.location(1.25, 2.5, name: 'Place', address: 'Street'),
        {
          'type': 'location',
          'location': {
            'latitude': 1.25,
            'longitude': 2.5,
            'name': 'Place',
            'address': 'Street',
          },
        },
      );
    });

    test('builds reaction replies', () {
      expect(reply.reaction('wamid.1', '👍'), {
        'type': 'reaction',
        'reaction': {
          'message_id': 'wamid.1',
          'emoji': '👍',
        },
      });
    });

    test('builds template replies', () {
      expect(reply.template('welcome', 'en_US'), {
        'type': 'template',
        'template': {
          'name': 'welcome',
          'language': {'code': 'en_US'},
        },
      });
      expect(
        reply.template(
          'welcome',
          'en_US',
          components: [
            {
              'type': 'body',
              'parameters': [
                {'type': 'text', 'text': 'Rohit'},
              ],
            }
          ],
        ),
        {
          'type': 'template',
          'template': {
            'name': 'welcome',
            'language': {'code': 'en_US'},
            'components': [
              {
                'type': 'body',
                'parameters': [
                  {'type': 'text', 'text': 'Rohit'},
                ],
              }
            ],
          },
        },
      );
    });
  });
}
