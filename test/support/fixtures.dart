Map<String, dynamic> messagePayload({
  String messageId = 'wamid.TEST',
  String contact = '15551234567',
}) {
  return {
    'messaging_product': 'whatsapp',
    'contacts': [
      {
        'input': contact,
        'wa_id': contact,
      }
    ],
    'messages': [
      {
        'id': messageId,
      }
    ],
  };
}

Map<String, dynamic> successPayload() => {'success': true};

Map<String, dynamic> errorPayload({
  int code = 100,
  String type = 'OAuthException',
  String message = 'Invalid parameter',
  int? subcode,
  String trace = 'trace-id',
}) {
  final error = <String, dynamic>{
    'message': message,
    'type': type,
    'code': code,
    'fbtrace_id': trace,
  };
  if (subcode != null) {
    error['error_subcode'] = subcode;
  }
  return {
    'error': error,
  };
}

Map<String, dynamic> mediaUploadPayload({String mediaId = 'media-id'}) => {
      'id': mediaId,
    };

Map<String, dynamic> mediaPayload({
  String mediaId = 'media-id',
  String url = 'https://lookaside.fbsbx.com/whatsapp_business/xyz',
  String mimeType = 'image/jpeg',
}) {
  return {
    'id': mediaId,
    'url': url,
    'mime_type': mimeType,
    'sha256': 'abc123',
    'file_size': 1234,
  };
}

Map<String, dynamic> blockedUsersPayload() => {
      'data': [
        {'wa_id': '15551234567'},
        {'wa_id': '15559876543'},
      ],
      'paging': {
        'cursors': {
          'before': 'before-cursor',
          'after': 'after-cursor',
        },
      },
    };

Map<String, dynamic> blockUsersPayload() => {
      'block_users': {
        'added_users': [
          {'user': '15551234567'}
        ],
        'removed_users': [],
        'failed_users': [],
      },
    };

Map<String, dynamic> businessProfilePayload() => {
      'data': [
        {
          'about': 'We build things',
          'address': '1 Main Street',
          'description': 'A test business',
          'email': 'hello@example.com',
          'profile_picture_url': 'https://example.com/logo.png',
          'vertical': 'RETAIL',
          'websites': ['https://example.com'],
        }
      ],
    };

Map<String, dynamic> phoneNumberPayload() => {
      'id': 'phone-number-id',
      'display_phone_number': '+1 555 000 1111',
      'verified_name': 'Test Business',
      'quality_rating': 'GREEN',
      'platform_type': 'CLOUD_API',
      'code_verification_status': 'VERIFIED',
      'name_status': 'APPROVED',
      'is_official_business_account': true,
      'throughput': {'level': 'STANDARD'},
      'webhook_configuration': {'application': 'whatsapp'},
    };

Map<String, dynamic> resumableSessionPayload({
  String uploadId = 'upload-id',
  String hash = 'upload-hash',
}) {
  return {
    'id': uploadId,
    'h': hash,
    'file_offset': 0,
  };
}

Map<String, dynamic> webhookPayload() {
  return {
    'object': 'whatsapp_business_account',
    'entry': [
      {
        'id': 'waba-id',
        'changes': [
          {
            'field': 'messages',
            'value': {
              'messaging_product': 'whatsapp',
              'metadata': {
                'display_phone_number': '15550001111',
                'phone_number_id': 'phone-number-id',
              },
              'contacts': [
                {
                  'profile': {'name': 'Test User'},
                  'wa_id': '15551234567',
                }
              ],
              'messages': [
                {
                  'from': '15551234567',
                  'id': 'wamid.INCOMING',
                  'timestamp': '1700000000',
                  'type': 'text',
                  'text': {'body': 'Hello'},
                  'context': {'id': 'wamid.PARENT'},
                },
                {
                  'from': '15551234567',
                  'id': 'wamid.IMAGE',
                  'timestamp': '1700000001',
                  'type': 'image',
                  'image': {
                    'id': 'media-incoming',
                    'mime_type': 'image/jpeg',
                    'caption': 'A photo',
                    'sha256': 'hash',
                  },
                },
                {
                  'from': '15551234567',
                  'id': 'wamid.REPLY',
                  'timestamp': '1700000002',
                  'type': 'interactive',
                  'interactive': {
                    'type': 'button_reply',
                    'button_reply': {
                      'id': 'yes',
                      'title': 'Yes',
                    },
                  },
                },
                {
                  'from': '15551234567',
                  'id': 'wamid.REACTION',
                  'timestamp': '1700000003',
                  'type': 'reaction',
                  'reaction': {
                    'message_id': 'wamid.IMAGE',
                    'emoji': '👍',
                  },
                },
              ],
              'statuses': [
                {
                  'id': 'wamid.OUTGOING',
                  'status': 'delivered',
                  'timestamp': '1700000004',
                  'recipient_id': '15551234567',
                  'conversation': {'id': 'conversation-id'},
                  'pricing': {'billable': true},
                }
              ],
            },
          }
        ],
      }
    ],
  };
}
