import 'package:whatsapp/src/services/base_service.dart';
import 'package:whatsapp/src/utils/response/whatsapp_phone_number_response.dart';
import 'package:whatsapp/src/utils/response/whatsapp_response.dart';

class PhoneService extends BaseService {
  PhoneService(super.accessToken, super.fromNumberId, super.request);

  /// Requests a verification code for the business phone number.
  ///
  /// [codeMethod] must be `SMS`, `VOICE` or `IVR`. [language] is a locale such
  /// as `en_US`.
  Future<WhatsAppResponse> requestCode(
      String? codeMethod, String? language) async {
    final method = (codeMethod ?? 'SMS').trim().toUpperCase();
    if (!const {'SMS', 'VOICE', 'IVR'}.contains(method)) {
      throw ArgumentError.value(
        codeMethod,
        'codeMethod',
        'Expected SMS, VOICE or IVR.',
      );
    }
    final locale = (language ?? 'en_US').trim();

    final query = Uri(
      queryParameters: {
        'code_method': method,
        'language': locale,
      },
    ).query;
    final url = '$fromNumberId/request_code?$query';

    return executeApiCall(
      () => request.postWithResponse(url, headers, null),
      (json) => WhatsAppResponse.fromJson(json),
    );
  }

  /// Verifies the code received for the business phone number.
  Future<WhatsAppResponse> verifyCode(int code) async {
    if (code < 0) {
      throw ArgumentError.value(code, 'code', 'The code cannot be negative.');
    }

    final Map<String, dynamic> body = {
      'code': code.toString(),
    };

    final url = '$fromNumberId/verify_code';

    return executeApiCall(
      () => request.postWithResponse(url, headers, body),
      (json) => WhatsAppResponse.fromJson(json),
    );
  }

  /// Gets the business phone number details.
  ///
  /// [fields] defaults to the commonly used fields. The endpoint is
  /// `GET /{phone-number-id}`.
  Future<WhatsAppPhoneNumberResponse> getPhoneNumber(
      {List<String>? fields}) async {
    final requested = fields == null || fields.isEmpty
        ? const [
            'display_phone_number',
            'verified_name',
            'quality_rating',
            'platform_type',
            'code_verification_status',
            'name_status',
            'is_official_business_account',
            'throughput',
            'webhook_configuration',
          ]
        : fields;

    final query = Uri(
      queryParameters: {'fields': requested.join(',')},
    ).query;
    final url = '$fromNumberId?$query';

    return executeApiCall(
      () => request.getWithResponse(url, headers),
      (json) => WhatsAppPhoneNumberResponse.fromJson(json),
    );
  }
}
