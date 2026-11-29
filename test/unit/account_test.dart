import 'package:test/test.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  group('AccountService', () {
    test('blockUsers builds the block payload', () async {
      final harness = ApiHarness();
      harness.respondJson(blockUsersPayload());

      final result = await harness.whatsapp.blockUsers(
        users: ['15551234567'],
      );

      expect(result.isSuccess(), isTrue);
      expect(harness.lastRequest.method, 'POST');
      expect(
        harness.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-number-id/block_users',
      );
      expect(harness.lastBody, {
        'messaging_product': 'whatsapp',
        'block_users': [
          {'user': '15551234567'}
        ],
      });
    });

    test('unblockUsers uses DELETE', () async {
      final harness = ApiHarness();
      harness.respondJson(blockUsersPayload());

      await harness.whatsapp.unblockUsers(users: ['15551234567']);

      expect(harness.lastRequest.method, 'DELETE');
      expect(harness.lastBody['block_users'], [
        {'user': '15551234567'}
      ]);
    });

    test('getBlockedUsers encodes pagination parameters', () async {
      final harness = ApiHarness();
      harness.respondJson(blockedUsersPayload());

      final result = await harness.whatsapp.getBlockedUsers(
        limit: 10,
        before: 'before cursor',
        after: 'after cursor',
      );

      expect(harness.lastRequest.method, 'GET');
      final uri = harness.lastRequest.uri;
      expect(uri.queryParameters['limit'], '10');
      expect(uri.queryParameters['before'], 'before cursor');
      expect(uri.queryParameters['after'], 'after cursor');
      expect(result.getUsersList(), ['15551234567', '15559876543']);
      expect(result.getCursorBefore(), 'before-cursor');
      expect(result.getCursorAfter(), 'after-cursor');
    });

    test('accountMigrationRegister sends backup data', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.accountMigrationRegister(
        digitsPinCode: '123456',
        password: 'backup-password',
        backupData: 'backup-data',
      );

      expect(harness.lastBody, {
        'messaging_product': 'whatsapp',
        'pin': '123456',
        'backup': {
          'password': 'backup-password',
          'data': 'backup-data',
        },
      });
    });

    test('register sends a string PIN and data localization region', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.register(
        pin: 123456,
        enableLocalStorage: true,
        dataLocalizationRegion: 'DE',
      );

      expect(harness.lastBody, {
        'messaging_product': 'whatsapp',
        'pin': '123456',
        'data_localization_region': 'DE',
      });
      expect(harness.lastBody.containsKey('enable_local_storage'), isFalse);
    });

    test('registerWithPin preserves leading zeros', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.registrationService.registerWithPin('001234');

      expect(harness.lastBody['pin'], '001234');
    });

    test('registerWithPin rejects invalid PINs', () async {
      final harness = ApiHarness();

      await expectLater(
        harness.whatsapp.registrationService.registerWithPin('123'),
        throwsArgumentError,
      );
      await expectLater(
        harness.whatsapp.registrationService.registerWithPin('abcdef'),
        throwsArgumentError,
      );
    });

    test('deRegister posts to the deregister endpoint', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.deRegister();

      expect(
        harness.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-number-id/deregister',
      );
      expect(harness.lastRequest.method, 'POST');
    });

    test('twoStepVerification posts the PIN to the phone number', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.twoStepVerification(pin: 123456);

      expect(
        harness.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-number-id',
      );
      expect(harness.lastBody, {'pin': '123456'});
    });

    test('twoStepVerificationWithPin preserves leading zeros', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.registrationService
          .twoStepVerificationWithPin('001234');

      expect(harness.lastBody, {'pin': '001234'});
    });

    test('custom requests use the phone number as the prefix', () async {
      final harness = ApiHarness();
      harness.respondJson(messagePayload());

      await harness.whatsapp.sendCustomRequest(
        path: '/messages',
        payload: {
          'messaging_product': 'whatsapp',
          'to': '15551234567',
          'type': 'text',
          'text': {'body': 'Custom'},
        },
      );

      expect(
        harness.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-number-id/messages',
      );
      expect(harness.lastBody['text'], {'body': 'Custom'});
    });
  });

  group('Phone verification', () {
    test('requestCode uses query parameters', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      final result = await harness.whatsapp.requestCode(
        codeMethod: 'voice',
        language: 'en_US',
      );

      expect(result.isSuccess(), isTrue);
      expect(harness.lastRequest.method, 'POST');
      final uri = harness.lastRequest.uri;
      expect(uri.path, '/v27.0/phone-number-id/request_code');
      expect(uri.queryParameters['code_method'], 'VOICE');
      expect(uri.queryParameters['language'], 'en_US');
      expect(harness.lastRequest.body, isNull);
    });

    test('requestCode uses documented defaults', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.requestCode();

      final query = harness.lastRequest.uri.queryParameters;
      expect(query['code_method'], 'SMS');
      expect(query['language'], 'en_US');
    });

    test('requestCode rejects unsupported methods', () async {
      final harness = ApiHarness();

      await expectLater(
        harness.whatsapp.requestCode(codeMethod: 'EMAIL'),
        throwsArgumentError,
      );
      expect(harness.transport.requests, isEmpty);
    });

    test('verifyCode sends a JSON code', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.verifyCode(code: 123456);

      expect(
        harness.lastRequest.uri.toString(),
        'https://graph.facebook.com/v27.0/phone-number-id/verify_code',
      );
      expect(harness.lastBody, {'code': '123456'});
    });
  });
}
