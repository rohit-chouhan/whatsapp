import 'dart:convert';

import 'package:test/test.dart';
import 'package:whatsapp/src/utils/crypto/sha256.dart';
import 'package:whatsapp/whatsapp.dart';

import '../support/fixtures.dart';

void main() {
  group('SHA-256 and HMAC-SHA256', () {
    test('matches the FIPS test vector for abc', () {
      expect(
        hexEncode(sha256(utf8.encode('abc'))),
        'ba7816bf8f01cfea414140de5dae2223'
        'b00361a396177a9cb410ff61f20015ad',
      );
    });

    test('matches the empty input vector', () {
      expect(
        hexEncode(sha256(const [])),
        'e3b0c44298fc1c149afbf4c8996fb924'
        '27ae41e4649b934ca495991b7852b855',
      );
    });

    test('matches the HMAC-SHA256 test vector', () {
      expect(
        hexEncode(
          hmacSha256(
            utf8.encode('key'),
            utf8.encode('The quick brown fox jumps over the lazy dog'),
          ),
        ),
        'f7bc83f430538424b13298e6aa6fb143'
        'ef4d59a14946175997479dbc2d1a3cd8',
      );
    });

    test('constant time comparison behaves like equality', () {
      expect(constantTimeEquals('abc', 'abc'), isTrue);
      expect(constantTimeEquals('abc', 'abd'), isFalse);
      expect(constantTimeEquals('abc', 'ab'), isFalse);
    });
  });

  group('Webhook signatures and handshake', () {
    const payload = '{"object":"whatsapp_business_account"}';
    const secret = 'app-secret';

    test('accepts a valid signature', () {
      final signature = WhatsAppWebhook.signPayload(
        payload: payload,
        appSecret: secret,
      );

      expect(
        WhatsAppWebhook.isValidSignature(
          payload: payload,
          signature: signature,
          appSecret: secret,
        ),
        isTrue,
      );
    });

    test('accepts signatures without the sha256 prefix', () {
      final signature = WhatsAppWebhook.signPayload(
        payload: payload,
        appSecret: secret,
      );

      expect(
        WhatsAppWebhook.isValidSignature(
          payload: payload,
          signature: signature.substring('sha256='.length),
          appSecret: secret,
        ),
        isTrue,
      );
    });

    test('rejects tampered payloads', () {
      final signature = WhatsAppWebhook.signPayload(
        payload: payload,
        appSecret: secret,
      );

      expect(
        WhatsAppWebhook.isValidSignature(
          payload: '$payload ',
          signature: signature,
          appSecret: secret,
        ),
        isFalse,
      );
    });

    test('rejects empty secrets and malformed signatures', () {
      expect(
        WhatsAppWebhook.isValidSignature(
          payload: payload,
          signature: 'sha256=abc',
          appSecret: '',
        ),
        isFalse,
      );
      expect(
        WhatsAppWebhook.isValidSignature(
          payload: payload,
          signature: 'sha256=not-a-real-signature',
          appSecret: secret,
        ),
        isFalse,
      );
    });

    test('verifies the GET handshake', () {
      expect(
        WhatsAppWebhook.verifyHandshake(
          mode: 'subscribe',
          token: 'verify-token',
          challenge: '12345',
          verifyToken: 'verify-token',
        ),
        '12345',
      );
      expect(
        WhatsAppWebhook.verifyHandshake(
          mode: 'subscribe',
          token: 'wrong',
          challenge: '12345',
          verifyToken: 'verify-token',
        ),
        isNull,
      );
      expect(
        WhatsAppWebhook.verifyHandshake(
          mode: 'unsubscribe',
          token: 'verify-token',
          challenge: '12345',
          verifyToken: 'verify-token',
        ),
        isNull,
      );
    });
  });

  group('Webhook parsing', () {
    test('parses messages, contacts and metadata', () {
      final webhook = WhatsAppWebhook.fromJson(webhookPayload());

      expect(webhook.object, 'whatsapp_business_account');
      expect(webhook.entries, hasLength(1));
      expect(webhook.events, hasLength(1));
      expect(webhook.events.first.field, 'messages');
      expect(webhook.messages, hasLength(4));
      expect(webhook.contacts.first.waId, '15551234567');
      expect(webhook.contacts.first.profileName, 'Test User');
      expect(webhook.events.first.value.displayPhoneNumber, '15550001111');
      expect(webhook.events.first.value.phoneNumberId, 'phone-number-id');
    });

    test('parses text and media messages', () {
      final messages = WhatsAppWebhook.fromJson(webhookPayload()).messages;

      final text = messages[0];
      expect(text.type, 'text');
      expect(text.text, 'Hello');
      expect(text.contextMessageId, 'wamid.PARENT');
      expect(text.sentAt, isNotNull);
      expect(text.isMedia, isFalse);

      final image = messages[1];
      expect(image.type, 'image');
      expect(image.isMedia, isTrue);
      expect(image.mediaId, 'media-incoming');
      expect(image.mediaMimeType, 'image/jpeg');
      expect(image.mediaCaption, 'A photo');
      expect(image.mediaSha256, 'hash');
      expect(image.mediaUrl, isNull);
    });

    test('parses interactive replies and reactions', () {
      final messages = WhatsAppWebhook.fromJson(webhookPayload()).messages;

      expect(messages[2].replyId, 'yes');
      expect(messages[2].replyTitle, 'Yes');
      expect(messages[3].reactionEmoji, '👍');
      expect(messages[3].reactionMessageId, 'wamid.IMAGE');
    });

    test('parses statuses', () {
      final statuses = WhatsAppWebhook.fromJson(webhookPayload()).statuses;

      expect(statuses, hasLength(1));
      expect(statuses.first.id, 'wamid.OUTGOING');
      expect(statuses.first.status, 'delivered');
      expect(statuses.first.recipientId, '15551234567');
      expect(statuses.first.conversation, {'id': 'conversation-id'});
      expect(statuses.first.pricing, {'billable': true});
      expect(statuses.first.changedAt, isNotNull);
    });

    test('parses Flow responses', () {
      final webhook = WhatsAppWebhook.fromJson({
        'object': 'whatsapp_business_account',
        'entry': [
          {
            'id': 'waba',
            'changes': [
              {
                'field': 'messages',
                'value': {
                  'messages': [
                    {
                      'from': '15551234567',
                      'id': 'wamid.FLOW',
                      'timestamp': '1700000000',
                      'type': 'interactive',
                      'interactive': {
                        'type': 'nfm_reply',
                        'nfm_reply': {
                          'name': 'flow',
                          'response_json': '{"screen":"DONE","name":"Rohit"}',
                        },
                      },
                    }
                  ],
                },
              }
            ],
          }
        ],
      });

      expect(webhook.messages.single.flowResponse, {
        'screen': 'DONE',
        'name': 'Rohit',
      });
    });

    test('handles empty and partial payloads', () {
      final empty = WhatsAppWebhook.fromJson(const {});

      expect(empty.object, '');
      expect(empty.entries, isEmpty);
      expect(empty.messages, isEmpty);
      expect(empty.statuses, isEmpty);
      expect(empty.events, isEmpty);
    });

    test('parses webhook errors', () {
      final webhook = WhatsAppWebhook.fromJson({
        'object': 'whatsapp_business_account',
        'entry': [
          {
            'id': 'waba',
            'changes': [
              {
                'field': 'messages',
                'value': {
                  'errors': [
                    {
                      'code': 131026,
                      'title': 'Message undeliverable',
                      'message': 'The message could not be delivered.',
                      'error_data': {'details': 'recipient unavailable'},
                    }
                  ],
                },
              }
            ],
          }
        ],
      });

      final error = webhook.events.single.value.errors.single;
      expect(error.code, '131026');
      expect(error.title, 'Message undeliverable');
      expect(error.message, contains('could not be delivered'));
      expect(error.errorData, {'details': 'recipient unavailable'});
    });
  });
}
