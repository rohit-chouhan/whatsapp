import 'package:test/test.dart';

import 'integration_config.dart';

void main() {
  final config = IntegrationConfig.load();

  group('Live text messages', () {
    test('sendMessage returns a message ID', () async {
      final result = await config.whatsapp.sendMessage(
        phoneNumber: config.recipient,
        text: 'WhatsApp Flutter 4.2.0 integration test '
            '(${DateTime.now().toUtc().toIso8601String()})',
        previewUrl: false,
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getMessageId(), isNotEmpty);
      expect(result.getContactId(), isNotEmpty);
    });

    test('getLink produces a usable link', () {
      final link = config.whatsapp.getLink(
        phoneNumber: config.recipient,
        message: 'Hello from 4.2.0',
        shortLink: true,
      );

      expect(link, startsWith('https://wa.me/'));
      expect(link, contains('Hello'));
    });
  }, skip: config.skipReason);
}
