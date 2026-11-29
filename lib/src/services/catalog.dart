import 'package:whatsapp/src/services/base_service.dart';
import 'package:whatsapp/src/utils/response/whatsapp_response.dart';

class CatalogService extends BaseService {
  CatalogService(super.accessToken, super.fromNumberId, super.request);

  /// Send a catalog message to the specified phone number.
  Future<WhatsAppResponse> sendCatalogMessage({
    required String phoneNumber,
    required String productRetailerId,
    String? headerText,
    String? bodyText,
    String? footerText,
  }) async {
    final Map<String, dynamic> body = {
      'messaging_product': 'whatsapp',
      'recipient_type': 'individual',
      'to': phoneNumber.trim(),
      'type': 'interactive',
      'interactive': {
        'type': 'catalog_message',
        'action': {
          'name': 'catalog_message',
          'parameters': {
            'thumbnail_product_retailer_id': productRetailerId,
          },
        },
      },
    };

    if (headerText != null && headerText.isNotEmpty) {
      body['interactive']['header'] = {
        'type': 'text',
        'text': headerText,
      };
    }
    if (bodyText != null && bodyText.isNotEmpty) {
      body['interactive']['body'] = {'text': bodyText};
    }
    if (footerText != null && footerText.isNotEmpty) {
      body['interactive']['footer'] = {'text': footerText};
    }

    final url = '$fromNumberId/messages';

    return executeApiCall(
      () => request.postWithResponse(url, headers, body),
      (json) => WhatsAppResponse.fromJson(json),
    );
  }

  /// Send a product message to the specified phone number.
  Future<WhatsAppResponse> sendProductMessage({
    required String phoneNumber,
    required String catalogId,
    required String productRetailerId,
    String? bodyText,
    String? footerText,
  }) async {
    final Map<String, dynamic> body = {
      'messaging_product': 'whatsapp',
      'recipient_type': 'individual',
      'to': phoneNumber.trim(),
      'type': 'interactive',
      'interactive': {
        'type': 'product',
        'action': {
          'catalog_id': catalogId,
          'product_retailer_id': productRetailerId,
        },
      },
    };

    if (bodyText != null && bodyText.isNotEmpty) {
      body['interactive']['body'] = {'text': bodyText};
    }
    if (footerText != null && footerText.isNotEmpty) {
      body['interactive']['footer'] = {'text': footerText};
    }

    final url = '$fromNumberId/messages';

    return executeApiCall(
      () => request.postWithResponse(url, headers, body),
      (json) => WhatsAppResponse.fromJson(json),
    );
  }
}
