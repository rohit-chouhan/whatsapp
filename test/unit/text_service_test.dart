import 'package:test/test.dart';
import 'package:whatsapp/whatsapp.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  group('TextService', () {
    test('sendMessage sends a text message', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      final result = await harness.whatsapp.sendMessage(
        phoneNumber: ' 15551234567 ',
        text: 'Hello from the test suite',
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getMessageId(), 'wamid.TEST');
      expect(result.getContactId(), '15551234567');
      expect(harness.lastRequest.method, 'POST');
      expect(
        harness.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-number-id/messages',
      );
      expect(
        harness.lastRequest.headers['Authorization'],
        'Bearer test-token',
      );
      expect(harness.lastBody, {
        'messaging_product': 'whatsapp',
        'recipient_type': 'individual',
        'to': '15551234567',
        'type': 'text',
        'text': {
          'preview_url': false,
          'body': 'Hello from the test suite',
        },
      });
    });

    test('sendMessage sends preview_url when requested', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendMessage(
        phoneNumber: '15551234567',
        text: 'https://example.com',
        previewUrl: true,
      );

      final text = harness.lastBody['text'] as Map<String, dynamic>;
      expect(text['preview_url'], isTrue);
    });

    test('rejects an empty recipient before calling the API', () async {
      final harness = ApiHarness();

      await expectLater(
        harness.whatsapp.sendMessage(phoneNumber: '  ', text: 'Hello'),
        throwsArgumentError,
      );
      expect(harness.transport.requests, isEmpty);
    });

    test('maps API errors to typed exceptions', () async {
      final harness = ApiHarness();
      harness.respondJson(
        errorPayload(code: 100, message: 'Invalid parameter'),
        statusCode: 400,
      );

      await expectLater(
        harness.whatsapp.sendMessage(
          phoneNumber: '15551234567',
          text: 'Hello',
        ),
        throwsA(isA<WhatsAppValidationException>()),
      );
    });

    test('maps transport errors to NetworkException', () async {
      final harness = ApiHarness();
      harness.transport.error = const HttpTransportException('offline');

      await expectLater(
        harness.whatsapp.sendMessage(
          phoneNumber: '15551234567',
          text: 'Hello',
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('getLink builds api.whatsapp.com links by default', () {
      final harness = ApiHarness();

      final link = harness.whatsapp.getLink(
        phoneNumber: '+1 (555) 123-4567',
        message: 'Hello World',
      );

      expect(
        link,
        'https://api.whatsapp.com/send?phone=15551234567'
        '&text=Hello%20World',
      );
    });

    test('getLink builds wa.me short links', () {
      final harness = ApiHarness();

      final link = harness.whatsapp.getLink(
        phoneNumber: '15551234567',
        message: 'Hello',
        shortLink: true,
      );

      expect(link, 'https://wa.me/15551234567?text=Hello');
    });

    test('getLink applies message formatting', () {
      final harness = ApiHarness();

      final link = harness.whatsapp.getLink(
        phoneNumber: '15551234567',
        message: 'Hello World Today 1555',
        shortLink: true,
        bold: ['World'],
        italic: ['Hello'],
        strikethrough: ['Today'],
        monospace: ['1555'],
      );

      final message = Uri.decodeComponent(link.split('text=').last);
      expect(message, contains('*World*'));
      expect(message, contains('_Hello_'));
      expect(message, contains('~Today~'));
      expect(message, contains('```1555```'));
    });

    test('service-specific getters return the same service', () {
      final harness = ApiHarness();

      expect(
        identical(harness.whatsapp.textService, harness.whatsapp.textService),
        isTrue,
      );
    });
  });
}
