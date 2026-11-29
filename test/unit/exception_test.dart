import 'package:test/test.dart';
import 'package:whatsapp/whatsapp.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';

void main() {
  WhatsAppException parse(Map<String, dynamic> body, int statusCode) {
    return WhatsAppException.fromResponse(
      jsonResponse(body, statusCode: statusCode),
    );
  }

  group('WhatsAppException.fromResponse', () {
    test('maps authentication failures', () {
      final error = parse(
        errorPayload(code: 190, type: 'OAuthException'),
        401,
      );

      expect(error, isA<WhatsAppAuthenticationException>());
      expect(error.statusCode, 401);
      expect(error.errorCode, '190');
      expect(error.errorType, 'authentication');
    });

    test('maps validation failures', () {
      final error = parse(
        errorPayload(code: 100, message: 'Invalid parameter'),
        400,
      );

      expect(error, isA<WhatsAppValidationException>());
      expect(error.message, 'Invalid parameter');
      expect(error.errorCode, '100');
    });

    test('maps rate limits', () {
      final error = parse(
        errorPayload(code: 130429, type: 'OAuthException'),
        429,
      );

      expect(error, isA<WhatsAppRateLimitException>());
      expect(error.errorType, 'rate_limit');
    });

    test('maps rate limit error codes without a 429 status', () {
      final error = parse(errorPayload(code: 80007), 400);

      expect(error, isA<WhatsAppRateLimitException>());
    });

    test('maps server failures', () {
      final error = parse(errorPayload(message: 'Try again'), 500);

      expect(error, isA<WhatsAppServerException>());
      expect(error.errorType, 'server');
    });

    test('maps non-JSON error bodies', () {
      final error = WhatsAppException.fromResponse(
        textResponse('<html>Bad gateway</html>', statusCode: 502),
      );

      expect(error.statusCode, 502);
      expect(error.message, contains('non-JSON'));
    });

    test('maps unknown error objects', () {
      final error = parse(const {'error': 'unexpected'}, 400);

      expect(error.message, contains('unknown error'));
    });

    test('includes details and trace IDs', () {
      final error = parse(
        errorPayload(
          code: 131009,
          message: 'Parameter value is not valid',
          subcode: 2494010,
        ),
        400,
      );

      expect(error.details, isNotNull);
      expect(error.errorSubcode, '2494010');
      expect(error.fbtraceId, 'trace-id');
      expect(error.toString(), contains('131009'));
      expect(error.toString(), contains('2494010'));
      expect(error.toString(), contains('trace-id'));
    });
  });

  group('Legacy exception constructors', () {
    test('subclasses keep the message and error type', () {
      expect(
        WhatsAppAuthenticationException('auth').errorType,
        'authentication',
      );
      expect(WhatsAppRateLimitException('rate').errorType, 'rate_limit');
      expect(WhatsAppValidationException('validation').errorType, 'validation');
    });

    test('network and JSON exceptions stringify', () {
      expect(NetworkException('offline').toString(), contains('offline'));
      expect(JsonFormatException('bad json').toString(), contains('bad json'));
      expect(HttpException('http').toString(), contains('http'));
    });
  });
}
