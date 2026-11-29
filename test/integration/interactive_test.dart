import 'package:test/test.dart';

import 'integration_config.dart';

void main() {
  final config = IntegrationConfig.load();

  group('Live interactive messages', () {
    test('sendInteractiveReplyButton', () async {
      final result = await config.whatsapp.sendInteractiveReplyButton(
        phoneNumber: config.recipient,
        headerInteractive: {'type': 'text', 'text': 'Integration test'},
        bodyText: 'Please choose an option.',
        footerText: 'WhatsApp Flutter 4.2.0',
        interactiveReplyButtons: [
          {
            'type': 'reply',
            'reply': {'id': 'yes', 'title': 'Yes'},
          },
          {
            'type': 'reply',
            'reply': {'id': 'no', 'title': 'No'},
          },
        ],
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getMessageId(), isNotEmpty);
    });

    test('sendInteractiveLists', () async {
      final result = await config.whatsapp.sendInteractiveLists(
        phoneNumber: config.recipient,
        headerText: 'Integration test',
        bodyText: 'Choose a row.',
        footerText: 'WhatsApp Flutter 4.2.0',
        buttonText: 'Open',
        sections: [
          {
            'title': 'Options',
            'rows': [
              {'id': 'one', 'title': 'One'},
              {'id': 'two', 'title': 'Two'},
            ],
          }
        ],
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getMessageId(), isNotEmpty);
    });

    test('sendCallToActionButton', () async {
      final result = await config.whatsapp.sendCallToActionButton(
        phoneNumber: config.recipient,
        headerText: 'Integration test',
        bodyText: 'Open the project website.',
        footerText: 'WhatsApp Flutter 4.2.0',
        buttonText: 'Open website',
        actionUrl: 'https://whatsapp-flutter.github.io',
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getMessageId(), isNotEmpty);
    });

    test('sendLocation', () async {
      final result = await config.whatsapp.sendLocation(
        phoneNumber: config.recipient,
        latitude: 37.7749,
        longitude: -122.4194,
        name: 'San Francisco',
        address: 'CA, USA',
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getMessageId(), isNotEmpty);
    });
  }, skip: config.skipReason);
}
