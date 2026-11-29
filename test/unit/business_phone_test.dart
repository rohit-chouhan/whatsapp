import 'package:test/test.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  group('BusinessService', () {
    test('getBusinessProfile requests selected fields', () async {
      final harness = ApiHarness();
      harness.respondJson(businessProfilePayload());

      final result = await harness.whatsapp.getBusinessProfile(
        scope: ['about', 'email'],
      );

      expect(result.isSuccess(), isTrue);
      expect(result.getAbout(), 'We build things');
      expect(result.getEmail(), 'hello@example.com');
      expect(result.getWebsites(), ['https://example.com']);

      final uri = harness.lastRequest.uri;
      expect(uri.path, '/v27.0/phone-number-id/whatsapp_business_profile');
      expect(uri.queryParameters['fields'], 'about,email');
    });

    test('getBusinessProfile uses the default field list', () async {
      final harness = ApiHarness();
      harness.respondJson(businessProfilePayload());

      await harness.whatsapp.getBusinessProfile();

      final fields = harness.lastRequest.uri.queryParameters['fields'] ?? '';
      expect(fields, contains('about'));
      expect(fields, contains('profile_picture_url'));
      expect(fields, contains('vertical'));
    });

    test('updateBusinessProfile maps industry to vertical', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.updateBusinessProfile(
        about: 'New about',
        address: 'New address',
        description: 'New description',
        industry: 'RETAIL',
        email: 'new@example.com',
        websites: ['https://example.com'],
        profilePictureHandle: 'handle',
      );

      expect(harness.lastBody, {
        'messaging_product': 'whatsapp',
        'about': 'New about',
        'address': 'New address',
        'description': 'New description',
        'vertical': 'RETAIL',
        'email': 'new@example.com',
        'websites': ['https://example.com'],
        'profile_picture_handle': 'handle',
      });
    });

    test('updateBusinessProfile omits fields that are not provided', () async {
      final harness = ApiHarness();
      harness.respondJson(successPayload());

      await harness.whatsapp.updateBusinessProfile(
        about: 'Only about',
      );

      expect(harness.lastBody, {
        'messaging_product': 'whatsapp',
        'about': 'Only about',
      });
    });
  });

  group('PhoneService', () {
    test('getPhoneNumber requests the default fields', () async {
      final harness = ApiHarness();
      harness.respondJson(phoneNumberPayload());

      final result = await harness.whatsapp.getPhoneNumber();

      expect(result.isSuccess(), isTrue);
      expect(result.getId(), 'phone-number-id');
      expect(result.getDisplayPhoneNumber(), '+1 555 000 1111');
      expect(result.getVerifiedName(), 'Test Business');
      expect(result.getQualityRating(), 'GREEN');
      expect(result.isOfficialBusinessAccount(), isTrue);
      expect(result.getThroughput(), {'level': 'STANDARD'});

      final uri = harness.lastRequest.uri;
      expect(uri.path, '/v27.0/phone-number-id');
      final fields = uri.queryParameters['fields'] ?? '';
      expect(fields, contains('display_phone_number'));
      expect(fields, contains('quality_rating'));
    });

    test('getPhoneNumber accepts a custom field list', () async {
      final harness = ApiHarness();
      harness.respondJson(phoneNumberPayload());

      await harness.whatsapp.getPhoneNumber(
        fields: ['verified_name'],
      );

      expect(
        harness.lastRequest.uri.queryParameters['fields'],
        'verified_name',
      );
    });
  });
}
