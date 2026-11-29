import 'package:test/test.dart';
import 'package:whatsapp/whatsapp.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  group('WhatsApp client', () {
    test('trims credentials and uses the default version', () async {
      final transport = FakeTransport();
      final whatsapp = WhatsApp(
        '  test-token  ',
        '  phone-id  ',
        Request(transport: transport),
      );
      transport.enqueueJson(messagePayload());

      await whatsapp.sendMessage(
        phoneNumber: '15551234567',
        text: 'Hello',
      );

      expect(whatsapp.request.url, 'https://graph.facebook.com/v27.0/');
      expect(
          transport.lastRequest.headers['Authorization'], 'Bearer test-token');
      expect(
        transport.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-id/messages',
      );
    });

    test('setVersion changes subsequent requests', () async {
      final harness = ApiHarness();
      harness.whatsapp.setVersion('v26.0');
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendMessage(
        phoneNumber: '15551234567',
        text: 'Hello',
      );

      expect(
        harness.lastRequest.uri.path,
        '/v26.0/phone-number-id/messages',
      );
    });

    test('exposes service-specific getters', () {
      final harness = ApiHarness();
      final whatsapp = harness.whatsapp;

      final getters = <Object Function()>[
        () => whatsapp.textService,
        () => whatsapp.imageService,
        () => whatsapp.audioService,
        () => whatsapp.documentService,
        () => whatsapp.videoService,
        () => whatsapp.stickerService,
        () => whatsapp.reactionService,
        () => whatsapp.locationService,
        () => whatsapp.interactiveService,
        () => whatsapp.contactService,
        () => whatsapp.mediaService,
        () => whatsapp.accountService,
        () => whatsapp.businessService,
        () => whatsapp.phoneService,
        () => whatsapp.registrationService,
        () => whatsapp.replyService,
        () => whatsapp.templateService,
        () => whatsapp.customService,
        () => whatsapp.flowService,
        () => whatsapp.catalogService,
        () => whatsapp.statusService,
        () => whatsapp.resumableService,
      ];

      for (final getter in getters) {
        expect(identical(getter(), getter()), isTrue);
      }
      expect(identical(whatsapp.request, whatsapp.request), isTrue);
    });

    test('delegates MIME type detection', () {
      final harness = ApiHarness();

      expect(
        harness.whatsapp.getAutoFileType(filePath: 'sample.webp'),
        'image/webp',
      );
    });

    test('delegates template messages with components', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendTemplateMessage(
        phoneNumber: '15551234567',
        template: 'welcome',
        language: 'en_US',
        components: [
          {
            'type': 'body',
            'parameters': [
              {'type': 'text', 'text': 'Rohit'},
            ],
          }
        ],
      );

      expect(harness.lastBody['type'], 'template');
    });
  });
}
