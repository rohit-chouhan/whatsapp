import 'package:whatsapp/src/services/base_service.dart';
import 'package:whatsapp/src/utils/response/whatsapp_response.dart';

class TemplateService extends BaseService {
  TemplateService(super.accessToken, super.fromNumberId, super.request);

  /// Sends a template with body parameters.
  ///
  /// The [placeholder] entries are wrapped in a `body` component. Use
  /// [sendTemplateMessage] for headers, buttons, carousels or named
  /// parameters.
  Future<WhatsAppResponse> sendTemplate(String phoneNumber, String template,
      String language, List<Map<String, dynamic>>? placeholder) async {
    return sendTemplateMessage(
      phoneNumber: phoneNumber,
      template: template,
      language: language,
      components: placeholder == null || placeholder.isEmpty
          ? null
          : [
              {
                'type': 'body',
                'parameters': placeholder,
              }
            ],
    );
  }

  /// Sends a template with full control over the `components` array.
  ///
  /// Example header + body + button components:
  ///
  /// ```dart
  /// components: [
  ///   {
  ///     'type': 'header',
  ///     'parameters': [
  ///       {
  ///         'type': 'image',
  ///         'image': {'id': mediaId},
  ///       },
  ///     ],
  ///   },
  ///   {
  ///     'type': 'body',
  ///     'parameters': [
  ///       {'type': 'text', 'text': 'Rohit'},
  ///     ],
  ///   },
  ///   {
  ///     'type': 'button',
  ///     'sub_type': 'url',
  ///     'index': 0,
  ///     'parameters': [
  ///       {'type': 'text', 'text': 'tracking-id'},
  ///     ],
  ///   },
  /// ]
  /// ```
  Future<WhatsAppResponse> sendTemplateMessage({
    required String phoneNumber,
    required String template,
    required String language,
    List<Map<String, dynamic>>? components,
  }) async {
    if (template.trim().isEmpty) {
      throw ArgumentError.value(
        template,
        'template',
        'A template name is required.',
      );
    }
    if (language.trim().isEmpty) {
      throw ArgumentError.value(
        language,
        'language',
        'A template language code is required.',
      );
    }

    final Map<String, dynamic> templateBody = {
      'name': template.trim(),
      'language': {'code': language.trim()},
    };
    if (components != null && components.isNotEmpty) {
      templateBody['components'] = components;
    }

    final Map<String, dynamic> body = {
      'messaging_product': 'whatsapp',
      'recipient_type': 'individual',
      'to': phoneNumber.trim(),
      'type': 'template',
      'template': templateBody,
    };

    final url = '$fromNumberId/messages';

    return executeApiCall(
      () => request.postWithResponse(url, headers, body),
      (json) => WhatsAppResponse.fromJson(json),
    );
  }
}
