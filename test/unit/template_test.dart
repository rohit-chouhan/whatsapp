import 'package:test/test.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  group('TemplateService', () {
    test('sendTemplate wraps body parameters', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendTemplate(
        phoneNumber: '15551234567',
        template: 'welcome',
        language: 'en_US',
        placeholder: [
          {'type': 'text', 'text': 'Rohit'},
          {'type': 'text', 'text': 'order-1'},
        ],
      );

      expect(harness.lastBody['type'], 'template');
      expect(harness.lastBody['template'], {
        'name': 'welcome',
        'language': {'code': 'en_US'},
        'components': [
          {
            'type': 'body',
            'parameters': [
              {'type': 'text', 'text': 'Rohit'},
              {'type': 'text', 'text': 'order-1'},
            ],
          }
        ],
      });
    });

    test('sendTemplate omits empty components', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendTemplate(
        phoneNumber: '15551234567',
        template: 'hello_world',
        language: 'en_US',
        placeholder: const [],
      );

      expect(harness.lastBody['template'], {
        'name': 'hello_world',
        'language': {'code': 'en_US'},
      });
    });

    test('sendTemplateMessage accepts full components', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendTemplateMessage(
        phoneNumber: '15551234567',
        template: 'order_update',
        language: 'en_US',
        components: [
          {
            'type': 'header',
            'parameters': [
              {
                'type': 'image',
                'image': {'id': 'image-id'},
              }
            ],
          },
          {
            'type': 'body',
            'parameters': [
              {'type': 'text', 'text': 'Rohit'},
            ],
          },
          {
            'type': 'button',
            'sub_type': 'url',
            'index': 0,
            'parameters': [
              {'type': 'text', 'text': 'tracking-id'},
            ],
          },
        ],
      );

      final template = harness.lastBody['template'] as Map<String, dynamic>;
      final components = template['components'] as List;
      expect(components, hasLength(3));
      expect(template['name'], 'order_update');
    });

    test('sendTemplateMessage supports named parameters', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendTemplateMessage(
        phoneNumber: '15551234567',
        template: 'order_update',
        language: 'en_US',
        components: [
          {
            'type': 'body',
            'parameters': [
              {
                'type': 'text',
                'parameter_name': 'first_name',
                'text': 'Rohit',
              }
            ],
          }
        ],
      );

      final template = harness.lastBody['template'] as Map<String, dynamic>;
      final body = (template['components'] as List).first as Map;
      final parameter = (body['parameters'] as List).first as Map;
      expect(parameter['parameter_name'], 'first_name');
    });

    test('rejects empty template names and languages', () async {
      final harness = ApiHarness();

      await expectLater(
        harness.whatsapp.sendTemplateMessage(
          phoneNumber: '15551234567',
          template: ' ',
          language: 'en_US',
        ),
        throwsArgumentError,
      );
      await expectLater(
        harness.whatsapp.sendTemplateMessage(
          phoneNumber: '15551234567',
          template: 'welcome',
          language: ' ',
        ),
        throwsArgumentError,
      );
      expect(harness.transport.requests, isEmpty);
    });
  });
}
