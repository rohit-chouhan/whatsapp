import 'package:test/test.dart';

import 'integration_config.dart';

void main() {
  final config = IntegrationConfig.load();

  group('Live business and phone details', () {
    test('getBusinessProfile returns profile fields', () async {
      final result = await config.whatsapp.getBusinessProfile();

      expect(result.isSuccess(), isTrue);
      expect(result.getFullResponse(), isNotEmpty);
    });

    test('getPhoneNumber returns the business number', () async {
      final result = await config.whatsapp.getPhoneNumber();

      expect(result.isSuccess(), isTrue);
      expect(result.getId(), isNotEmpty);
      expect(result.getDisplayPhoneNumber(), isNotEmpty);
    });

    test('getBlockedUsers returns a paged list', () async {
      final result = await config.whatsapp.getBlockedUsers(limit: 10);

      expect(result.isSuccess(), isTrue);
      expect(result.getFullResponse()['error'], isNull);
    });
  }, skip: config.skipReason);
}
