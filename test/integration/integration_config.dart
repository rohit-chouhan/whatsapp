import 'dart:io';

import 'package:whatsapp/whatsapp.dart';

/// Loads real API credentials from `.env` or the process environment.
///
/// Integration tests are skipped unless `RUN_INTEGRATION=true` is set, so
/// `dart test` never sends messages or touches a live account by accident.
class IntegrationConfig {
  IntegrationConfig._(this.env);

  factory IntegrationConfig.load() {
    final env = <String, String>{};

    final file = File('.env');
    if (file.existsSync()) {
      for (final line in file.readAsLinesSync()) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('#')) {
          continue;
        }
        final separator = trimmed.indexOf('=');
        if (separator <= 0) {
          continue;
        }
        final key = trimmed.substring(0, separator).trim();
        var value = trimmed.substring(separator + 1).trim();
        if (value.length >= 2 &&
            ((value.startsWith('"') && value.endsWith('"')) ||
                (value.startsWith("'") && value.endsWith("'")))) {
          value = value.substring(1, value.length - 1);
        }
        env[key] = value;
      }
    }

    for (final key in const [
      'ACCESS_TOKEN',
      'PHONE_NUMBER_ID',
      'RECEIPT_NUMBER',
      'INCOMING_WA_MESSAGE_ID',
      'APP_SECRET',
      'RUN_INTEGRATION',
    ]) {
      final value = Platform.environment[key];
      if (value != null && value.isNotEmpty) {
        env[key] = value;
      }
    }

    return IntegrationConfig._(env);
  }

  final Map<String, String> env;

  String? operator [](String key) => env[key];

  bool get enabled =>
      (env['RUN_INTEGRATION'] ?? '').trim().toLowerCase() == 'true';

  bool get hasCredentials {
    const required = ['ACCESS_TOKEN', 'PHONE_NUMBER_ID', 'RECEIPT_NUMBER'];
    return required.every((key) {
      final value = env[key];
      return value != null && value.isNotEmpty && !value.startsWith('YOUR_');
    });
  }

  String? get skipReason {
    if (!enabled) {
      return 'Set RUN_INTEGRATION=true in .env to run live API tests.';
    }
    if (!hasCredentials) {
      return 'Missing ACCESS_TOKEN, PHONE_NUMBER_ID or RECEIPT_NUMBER.';
    }
    return null;
  }

  WhatsApp get whatsapp => WhatsApp(
        env['ACCESS_TOKEN']!,
        env['PHONE_NUMBER_ID']!,
      );

  String get recipient => env['RECEIPT_NUMBER']!;

  String? get incomingMessageId => env['INCOMING_WA_MESSAGE_ID'];
}
