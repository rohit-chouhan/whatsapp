import 'package:test/test.dart';
import 'package:whatsapp/whatsapp.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  group('Interactive messages', () {
    test('sendInteractiveReplyButton builds a button payload', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendInteractiveReplyButton(
        phoneNumber: '15551234567',
        headerInteractive: {'type': 'text', 'text': 'Choose'},
        bodyText: 'Pick an option',
        footerText: 'Footer',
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

      expect(harness.lastBody['type'], 'interactive');
      final interactive =
          harness.lastBody['interactive'] as Map<String, dynamic>;
      expect(interactive['type'], 'button');
      expect(interactive['header'], {'type': 'text', 'text': 'Choose'});
      expect(interactive['body'], {'text': 'Pick an option'});
      expect(interactive['footer'], {'text': 'Footer'});
      expect(
        (interactive['action'] as Map<String, dynamic>)['buttons'],
        hasLength(2),
      );
    });

    test('sendInteractiveLists builds a list payload', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendInteractiveLists(
        phoneNumber: '15551234567',
        headerText: 'Our menu',
        bodyText: 'Choose a dish',
        footerText: 'Footer',
        buttonText: 'Open menu',
        sections: [
          {
            'title': 'Main',
            'rows': [
              {'id': 'pizza', 'title': 'Pizza'},
            ],
          }
        ],
      );

      final interactive =
          harness.lastBody['interactive'] as Map<String, dynamic>;
      expect(interactive['type'], 'list');
      expect(interactive['header'], {'type': 'text', 'text': 'Our menu'});
      expect(
        (interactive['action'] as Map<String, dynamic>)['button'],
        'Open menu',
      );
    });

    test('sendCallToActionButton builds a cta_url payload', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendCallToActionButton(
        phoneNumber: '15551234567',
        bodyText: 'Visit us',
        buttonText: 'Open website',
        actionUrl: 'https://example.com',
      );

      final interactive =
          harness.lastBody['interactive'] as Map<String, dynamic>;
      expect(interactive['type'], 'cta_url');
      expect(
        (interactive['action'] as Map<String, dynamic>)['parameters'],
        {'display_text': 'Open website', 'url': 'https://example.com'},
      );
    });

    test('sendFlowMessage builds a Flow payload', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendFlowMessage(
        phoneNumber: '15551234567',
        flowToken: 'flow-token',
        flowId: 'flow-id',
        flowCta: 'Start',
        flowActionPayload: {'screen': 'WELCOME'},
        headerText: 'Header',
        bodyText: 'Body',
        footerText: 'Footer',
      );

      final interactive =
          harness.lastBody['interactive'] as Map<String, dynamic>;
      expect(interactive['type'], 'flow');
      final parameters = (interactive['action']
          as Map<String, dynamic>)['parameters'] as Map<String, dynamic>;
      expect(parameters['flow_message_version'], '3');
      expect(parameters['flow_token'], 'flow-token');
      expect(parameters['flow_id'], 'flow-id');
      expect(parameters['flow_cta'], 'Start');
      expect(parameters['flow_action_payload'], {'screen': 'WELCOME'});
    });

    test('sendCatalogMessage includes the header', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendCatalogMessage(
        phoneNumber: '15551234567',
        productRetailerId: 'sku-1',
        headerText: 'Our catalog',
        bodyText: 'Browse',
        footerText: 'Footer',
      );

      final interactive =
          harness.lastBody['interactive'] as Map<String, dynamic>;
      expect(interactive['type'], 'catalog_message');
      expect(interactive['header'], {'type': 'text', 'text': 'Our catalog'});
      expect(interactive['body'], {'text': 'Browse'});
      expect(interactive['footer'], {'text': 'Footer'});
    });

    test('sendProductMessage builds a product payload', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendProductMessage(
        phoneNumber: '15551234567',
        catalogId: 'catalog-id',
        productRetailerId: 'sku-1',
        bodyText: 'Available now',
        footerText: 'Limited',
      );

      final interactive =
          harness.lastBody['interactive'] as Map<String, dynamic>;
      expect(interactive['type'], 'product');
      expect(interactive['action'], {
        'catalog_id': 'catalog-id',
        'product_retailer_id': 'sku-1',
      });
    });
  });

  group('Locations, contacts, reactions and replies', () {
    test('sendLocation sends coordinates as strings', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendLocation(
        phoneNumber: '15551234567',
        latitude: 37.7749,
        longitude: -122.4194,
        name: 'San Francisco',
        address: 'CA, USA',
      );

      expect(harness.lastBody['type'], 'location');
      expect(harness.lastBody['location'], {
        'latitude': '37.7749',
        'longitude': '-122.4194',
        'name': 'San Francisco',
        'address': 'CA, USA',
      });
    });

    test('sendLocationRequest builds a location request', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendLocationRequest(
        phoneNumber: '15551234567',
        text: 'Please share your location',
      );

      final interactive =
          harness.lastBody['interactive'] as Map<String, dynamic>;
      expect(interactive['type'], 'location_request_message');
      expect(interactive['action'], {'name': 'send_location'});
    });

    test('sendContactDetails builds a contact card', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendContactDetails(
        phoneNumber: '15551234567',
        dateOfBirth: '1990-01-01',
        person: {'formatted_name': 'John Doe'},
        phones: [
          {'phone': '+15551234567', 'type': 'WORK'},
        ],
        emails: [
          {'email': 'john@example.com', 'type': 'WORK'},
        ],
        addresses: [
          {'street': '1 Main St', 'city': 'Town', 'type': 'HOME'},
        ],
        organization: {'company': 'Example'},
        urls: [
          {'url': 'https://example.com', 'type': 'WORK'},
        ],
      );

      final contact =
          (harness.lastBody['contacts'] as List).first as Map<String, dynamic>;
      expect(contact['name'], {'formatted_name': 'John Doe'});
      expect(contact['birthday'], '1990-01-01');
      expect(contact['org'], {'company': 'Example'});
    });

    test('sendReaction builds a reaction payload', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendReaction(
        phoneNumber: '15551234567',
        messageId: 'wamid.INCOMING',
        emoji: '👍',
      );

      expect(harness.lastBody['reaction'], {
        'message_id': 'wamid.INCOMING',
        'emoji': '👍',
      });
    });

    test('reply builds a contextual reply', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.reply(
        phoneNumber: '15551234567',
        messageId: 'wamid.INCOMING',
        reply: Reply().text('Thanks!'),
      );

      expect(harness.lastBody['context'], {'message_id': 'wamid.INCOMING'});
      expect(harness.lastBody['type'], 'text');
      expect(harness.lastBody['text'], {'body': 'Thanks!'});
    });
  });
}
