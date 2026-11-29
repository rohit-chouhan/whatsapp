import 'dart:convert';
import 'dart:typed_data';

import '../utils/crypto/sha256.dart';

/// A parsed WhatsApp Cloud API webhook payload.
///
/// ```dart
/// final webhook = WhatsAppWebhook.fromJson(
///   jsonDecode(rawBody) as Map<String, dynamic>,
/// );
/// for (final message in webhook.messages) {
///   print('${message.from}: ${message.text ?? message.mediaId}');
/// }
/// ```
class WhatsAppWebhook {
  /// Creates a webhook payload.
  const WhatsAppWebhook({
    required this.object,
    required this.entries,
    required this.raw,
  });

  /// Parses a webhook JSON object.
  factory WhatsAppWebhook.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entry'] is List
        ? json['entry'] as List
        : (json['entries'] is List ? json['entries'] as List : const []);
    return WhatsAppWebhook(
      object: json['object']?.toString() ?? '',
      entries: rawEntries
          .whereType<Map>()
          .map((entry) => WhatsAppWebhookEntry.fromJson(
                Map<String, dynamic>.from(entry),
              ))
          .toList(growable: false),
      raw: json,
    );
  }

  /// The webhook object type, normally `whatsapp_business_account`.
  final String object;

  /// Webhook entries, one per WhatsApp Business Account.
  final List<WhatsAppWebhookEntry> entries;

  /// The original JSON payload.
  final Map<String, dynamic> raw;

  /// All change events in the payload.
  List<WhatsAppWebhookEvent> get events =>
      entries.expand((entry) => entry.changes).toList(growable: false);

  /// All contacts included in the payload.
  List<WhatsAppWebhookContact> get contacts =>
      events.expand((event) => event.value.contacts).toList(growable: false);

  /// All incoming messages in the payload.
  List<WhatsAppWebhookMessage> get messages =>
      events.expand((event) => event.value.messages).toList(growable: false);

  /// All message status updates in the payload.
  List<WhatsAppWebhookStatus> get statuses =>
      events.expand((event) => event.value.statuses).toList(growable: false);

  /// Validates an `X-Hub-Signature-256` header.
  ///
  /// [payload] must be the raw request body. Re-serialising JSON changes the
  /// bytes and invalidates the signature, so keep the original string or bytes.
  /// Returns `false` for an empty secret or malformed signature.
  static bool isValidSignature({
    required String payload,
    required String signature,
    required String appSecret,
  }) =>
      isValidSignatureBytes(
        payload: utf8.encode(payload),
        signature: signature,
        appSecret: appSecret,
      );

  /// Validates an `X-Hub-Signature-256` header against raw bytes.
  static bool isValidSignatureBytes({
    required List<int> payload,
    required String signature,
    required String appSecret,
  }) {
    if (appSecret.isEmpty) {
      return false;
    }

    var value = signature.trim();
    if (value.startsWith('sha256=')) {
      value = value.substring('sha256='.length);
    }
    if (value.length != 64) {
      return false;
    }

    final expected = hexEncode(
      hmacSha256(utf8.encode(appSecret), Uint8List.fromList(payload)),
    );
    return constantTimeEquals(value.toLowerCase(), expected);
  }

  /// Computes the signature for [payload] using [appSecret].
  ///
  /// Exposed for tests and for signing outgoing payloads in local tooling.
  static String signPayload({
    required String payload,
    required String appSecret,
  }) =>
      'sha256=${hexEncode(hmacSha256(utf8.encode(appSecret), utf8.encode(payload)))}';

  /// Handles the GET verification handshake used when saving a callback URL.
  ///
  /// Returns the challenge when [mode] is `subscribe` and [token] matches
  /// [verifyToken]. Otherwise returns `null`, and the endpoint should answer
  /// with HTTP 403.
  static String? verifyHandshake({
    required String mode,
    required String token,
    required String challenge,
    required String verifyToken,
  }) {
    if (mode == 'subscribe' &&
        verifyToken.isNotEmpty &&
        constantTimeEquals(token, verifyToken)) {
      return challenge;
    }
    return null;
  }
}

/// A single webhook entry.
class WhatsAppWebhookEntry {
  /// Creates an entry.
  const WhatsAppWebhookEntry({
    required this.id,
    required this.changes,
    required this.raw,
  });

  /// Parses an entry.
  factory WhatsAppWebhookEntry.fromJson(Map<String, dynamic> json) {
    final changesJson =
        json['changes'] is List ? json['changes'] as List : const [];
    return WhatsAppWebhookEntry(
      id: json['id']?.toString() ?? '',
      changes: changesJson
          .whereType<Map>()
          .map((change) => WhatsAppWebhookEvent.fromJson(
                Map<String, dynamic>.from(change),
              ))
          .toList(growable: false),
      raw: json,
    );
  }

  /// WhatsApp Business Account ID.
  final String id;

  /// Changes in this entry.
  final List<WhatsAppWebhookEvent> changes;

  /// The original entry JSON.
  final Map<String, dynamic> raw;
}

/// A change event inside a webhook entry.
class WhatsAppWebhookEvent {
  /// Creates an event.
  const WhatsAppWebhookEvent({
    required this.field,
    required this.value,
    required this.raw,
  });

  /// Parses an event.
  factory WhatsAppWebhookEvent.fromJson(Map<String, dynamic> json) {
    final valueJson = json['value'];
    return WhatsAppWebhookEvent(
      field: json['field']?.toString() ?? '',
      value: WhatsAppWebhookValue.fromJson(
        valueJson is Map ? Map<String, dynamic>.from(valueJson) : const {},
      ),
      raw: json,
    );
  }

  /// Subscribed field, for example `messages`.
  final String field;

  /// Parsed value.
  final WhatsAppWebhookValue value;

  /// The original event JSON.
  final Map<String, dynamic> raw;
}

/// The value of a `messages` webhook event.
class WhatsAppWebhookValue {
  /// Creates a value.
  const WhatsAppWebhookValue({
    required this.messagingProduct,
    required this.metadata,
    required this.contacts,
    required this.messages,
    required this.statuses,
    required this.errors,
    required this.raw,
  });

  /// Parses a value.
  factory WhatsAppWebhookValue.fromJson(Map<String, dynamic> json) {
    final metadataJson = json['metadata'];
    final contactsJson =
        json['contacts'] is List ? json['contacts'] as List : const [];
    final messagesJson =
        json['messages'] is List ? json['messages'] as List : const [];
    final statusesJson =
        json['statuses'] is List ? json['statuses'] as List : const [];
    final errorsJson =
        json['errors'] is List ? json['errors'] as List : const [];

    return WhatsAppWebhookValue(
      messagingProduct: json['messaging_product']?.toString(),
      metadata:
          metadataJson is Map ? Map<String, dynamic>.from(metadataJson) : null,
      contacts: contactsJson
          .whereType<Map>()
          .map((contact) => WhatsAppWebhookContact.fromJson(
                Map<String, dynamic>.from(contact),
              ))
          .toList(growable: false),
      messages: messagesJson
          .whereType<Map>()
          .map((message) => WhatsAppWebhookMessage.fromJson(
                Map<String, dynamic>.from(message),
              ))
          .toList(growable: false),
      statuses: statusesJson
          .whereType<Map>()
          .map((status) => WhatsAppWebhookStatus.fromJson(
                Map<String, dynamic>.from(status),
              ))
          .toList(growable: false),
      errors: errorsJson
          .whereType<Map>()
          .map((error) => WhatsAppWebhookError.fromJson(
                Map<String, dynamic>.from(error),
              ))
          .toList(growable: false),
      raw: json,
    );
  }

  /// Messaging product, normally `whatsapp`.
  final String? messagingProduct;

  /// Business phone number metadata.
  final Map<String, dynamic>? metadata;

  /// Contact profiles included in the payload.
  final List<WhatsAppWebhookContact> contacts;

  /// Incoming messages.
  final List<WhatsAppWebhookMessage> messages;

  /// Status updates for outgoing messages.
  final List<WhatsAppWebhookStatus> statuses;

  /// Top-level errors.
  final List<WhatsAppWebhookError> errors;

  /// The original value JSON.
  final Map<String, dynamic> raw;

  /// Business display phone number.
  String? get displayPhoneNumber =>
      metadata?['display_phone_number']?.toString();

  /// Business phone number ID.
  String? get phoneNumberId => metadata?['phone_number_id']?.toString();
}

/// A contact profile in a webhook payload.
class WhatsAppWebhookContact {
  /// Creates a contact.
  const WhatsAppWebhookContact({
    required this.waId,
    required this.profileName,
    required this.raw,
  });

  /// Parses a contact.
  factory WhatsAppWebhookContact.fromJson(Map<String, dynamic> json) {
    final profile = json['profile'];
    return WhatsAppWebhookContact(
      waId: json['wa_id']?.toString() ?? '',
      profileName: profile is Map ? profile['name']?.toString() : null,
      raw: json,
    );
  }

  /// WhatsApp ID (phone number).
  final String waId;

  /// Display name chosen by the user.
  final String? profileName;

  /// The original contact JSON.
  final Map<String, dynamic> raw;
}

/// An incoming WhatsApp message.
class WhatsAppWebhookMessage {
  /// Creates a message.
  const WhatsAppWebhookMessage({
    required this.id,
    required this.from,
    required this.timestamp,
    required this.type,
    required this.raw,
  });

  /// Parses a message.
  factory WhatsAppWebhookMessage.fromJson(Map<String, dynamic> json) {
    return WhatsAppWebhookMessage(
      id: json['id']?.toString() ?? '',
      from: json['from']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      raw: json,
    );
  }

  /// WhatsApp message ID (`wamid...`).
  final String id;

  /// Sender phone number.
  final String from;

  /// Unix timestamp in seconds, as a string.
  final String timestamp;

  /// Message type, for example `text`, `image`, `button`, `interactive`.
  final String type;

  /// The original message JSON.
  final Map<String, dynamic> raw;

  /// Parsed send time, when the timestamp is valid.
  DateTime? get sentAt {
    final seconds = int.tryParse(timestamp);
    return seconds == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
  }

  /// The message ID this message replies to, if any.
  String? get contextMessageId =>
      raw['context'] is Map ? (raw['context'] as Map)['id']?.toString() : null;

  /// Text body for text messages.
  String? get text =>
      raw['text'] is Map ? (raw['text'] as Map)['body']?.toString() : null;

  Map<String, dynamic>? get _media {
    final media = raw[type];
    return media is Map ? Map<String, dynamic>.from(media) : null;
  }

  /// Media ID for image, audio, video, document or sticker messages.
  String? get mediaId => _media?['id']?.toString();

  /// MIME type of a media message.
  String? get mediaMimeType =>
      _media?['mime_type']?.toString() ?? _media?['mimeType']?.toString();

  /// Caption for image, video or document messages.
  String? get mediaCaption => _media?['caption']?.toString();

  /// File name for document messages.
  String? get mediaFilename => _media?['filename']?.toString();

  /// Download URL included in newer webhooks.
  String? get mediaUrl => _media?['url']?.toString();

  /// SHA-256 hash of a media message.
  String? get mediaSha256 => _media?['sha256']?.toString();

  /// Whether this message contains media.
  bool get isMedia =>
      const {'image', 'audio', 'video', 'document', 'sticker'}.contains(type);

  /// Emoji for reaction messages.
  String? get reactionEmoji => raw['reaction'] is Map
      ? (raw['reaction'] as Map)['emoji']?.toString()
      : null;

  /// Message ID a reaction refers to.
  String? get reactionMessageId => raw['reaction'] is Map
      ? (raw['reaction'] as Map)['message_id']?.toString()
      : null;

  /// ID of a tapped reply button or list row.
  String? get replyId {
    final interactive = raw['interactive'];
    if (interactive is Map) {
      final buttonReply = interactive['button_reply'];
      if (buttonReply is Map) {
        return buttonReply['id']?.toString();
      }
      final listReply = interactive['list_reply'];
      if (listReply is Map) {
        return listReply['id']?.toString();
      }
    }
    final button = raw['button'];
    if (button is Map) {
      return button['payload']?.toString();
    }
    return null;
  }

  /// Title of a tapped reply button or list row.
  String? get replyTitle {
    final interactive = raw['interactive'];
    if (interactive is Map) {
      final buttonReply = interactive['button_reply'];
      if (buttonReply is Map) {
        return buttonReply['title']?.toString();
      }
      final listReply = interactive['list_reply'];
      if (listReply is Map) {
        return listReply['title']?.toString();
      }
    }
    final button = raw['button'];
    if (button is Map) {
      return button['text']?.toString();
    }
    return null;
  }

  /// Location payload for location messages.
  Map<String, dynamic>? get location {
    final value = raw['location'];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  /// Shared contacts for contact messages.
  List<Map<String, dynamic>> get contacts {
    final value = raw['contacts'];
    if (value is! List) {
      return const [];
    }
    return value
        .whereType<Map>()
        .map((contact) => Map<String, dynamic>.from(contact))
        .toList(growable: false);
  }

  /// Flow response payload, when this is a Flow submission.
  Map<String, dynamic>? get flowResponse {
    final interactive = raw['interactive'];
    if (interactive is Map) {
      final response = interactive['nfm_reply'];
      if (response is Map && response['response_json'] != null) {
        try {
          final decoded = jsonDecode(response['response_json'].toString());
          if (decoded is Map) {
            return Map<String, dynamic>.from(decoded);
          }
        } on FormatException {
          return null;
        }
      }
    }
    return null;
  }
}

/// A status update for a message sent by the business.
class WhatsAppWebhookStatus {
  /// Creates a status update.
  const WhatsAppWebhookStatus({
    required this.id,
    required this.status,
    required this.timestamp,
    required this.recipientId,
    required this.errors,
    required this.raw,
  });

  /// Parses a status update.
  factory WhatsAppWebhookStatus.fromJson(Map<String, dynamic> json) {
    final errorsJson =
        json['errors'] is List ? json['errors'] as List : const [];
    return WhatsAppWebhookStatus(
      id: json['id']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
      recipientId: json['recipient_id']?.toString(),
      errors: errorsJson
          .whereType<Map>()
          .map((error) => WhatsAppWebhookError.fromJson(
                Map<String, dynamic>.from(error),
              ))
          .toList(growable: false),
      raw: json,
    );
  }

  /// WhatsApp message ID.
  final String id;

  /// Status: `sent`, `delivered`, `read` or `failed`.
  final String status;

  /// Unix timestamp in seconds, as a string.
  final String timestamp;

  /// Recipient phone number.
  final String? recipientId;

  /// Errors for failed statuses.
  final List<WhatsAppWebhookError> errors;

  /// The original status JSON.
  final Map<String, dynamic> raw;

  /// Parsed status time, when the timestamp is valid.
  DateTime? get changedAt {
    final seconds = int.tryParse(timestamp);
    return seconds == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(seconds * 1000, isUtc: true);
  }

  /// Conversation information, when present.
  Map<String, dynamic>? get conversation {
    final value = raw['conversation'];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  /// Pricing information, when present.
  Map<String, dynamic>? get pricing {
    final value = raw['pricing'];
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }
}

/// An error included in a webhook payload.
class WhatsAppWebhookError {
  /// Creates an error.
  const WhatsAppWebhookError({
    required this.code,
    required this.title,
    required this.message,
    required this.errorData,
    required this.raw,
  });

  /// Parses an error.
  factory WhatsAppWebhookError.fromJson(Map<String, dynamic> json) {
    final data = json['error_data'];
    return WhatsAppWebhookError(
      code: json['code']?.toString(),
      title: json['title']?.toString(),
      message: json['message']?.toString(),
      errorData: data is Map ? Map<String, dynamic>.from(data) : null,
      raw: json,
    );
  }

  /// Error code.
  final String? code;

  /// Error title.
  final String? title;

  /// Human readable message.
  final String? message;

  /// Additional error data.
  final Map<String, dynamic>? errorData;

  /// The original error JSON.
  final Map<String, dynamic> raw;
}
