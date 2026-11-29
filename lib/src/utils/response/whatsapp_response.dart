import 'whatsapp_base_response.dart';

class WhatsAppResponse extends WhatsAppBaseResponse {
  final String _contactId;
  final String _messageId;

  /// Creates a [WhatsAppResponse] instance.
  WhatsAppResponse({
    required String contactId,
    required String messageId,
    required Map<String, dynamic> fullResponse,
  })  : _contactId = contactId,
        _messageId = messageId,
        super(fullResponse);

  /// Factory constructor to create a [WhatsAppResponse] from a JSON map.
  factory WhatsAppResponse.fromJson(Map<String, dynamic> json) {
    final contactsJson = json['contacts'];
    final String contactId = contactsJson is List &&
            contactsJson.isNotEmpty &&
            contactsJson.first is Map
        ? (contactsJson.first as Map)['wa_id']?.toString() ?? ''
        : '';

    final messagesJson = json['messages'];
    final String messageId = messagesJson is List &&
            messagesJson.isNotEmpty &&
            messagesJson.first is Map
        ? (messagesJson.first as Map)['id']?.toString() ?? ''
        : '';

    return WhatsAppResponse(
      contactId: contactId,
      messageId: messageId,
      fullResponse: json,
    );
  }

  /// Gets the WhatsApp ID of the recipient contact.
  String getContactId() {
    return _contactId;
  }

  /// Gets the unique ID of the sent message.
  String getMessageId() {
    return _messageId;
  }

  /// Checks if the message was successfully sent.
  ///
  /// Some endpoints (verification, registration) answer with
  /// `{"success": true}` instead of message IDs, so that response shape is
  /// accepted as well.
  @override
  bool isSuccess() {
    if (getFullResponse()['success'] == true) {
      return true;
    }
    return _messageId.isNotEmpty && _contactId.isNotEmpty;
  }
}
