import 'package:whatsapp/src/services/base_service.dart';
import 'package:whatsapp/src/utils/response/whatsapp_success_response.dart';

class RegistrationService extends BaseService {
  RegistrationService(super.accessToken, super.fromNumberId, super.request);

  /// Registers the business phone number with a numeric PIN.
  ///
  /// Prefer [registerWithPin] when the PIN may contain leading zeros.
  Future<WhatsAppSuccessResponse> register(
      int pin, bool? enableLocalStorage, String? dataLocalizationRegion) async {
    return registerWithPin(
      pin.toString().padLeft(6, '0'),
      enableLocalStorage: enableLocalStorage,
      dataLocalizationRegion: dataLocalizationRegion,
    );
  }

  /// Registers the business phone number with a string PIN.
  ///
  /// [dataLocalizationRegion] is sent as `data_localization_region` when it is
  /// not empty. The [enableLocalStorage] argument is kept for backwards
  /// compatibility and no longer controls the payload.
  Future<WhatsAppSuccessResponse> registerWithPin(
    String pin, {
    bool? enableLocalStorage,
    String? dataLocalizationRegion,
  }) async {
    final value = pin.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      throw ArgumentError.value(
        pin,
        'pin',
        'WhatsApp requires a 6-digit registration PIN.',
      );
    }

    final Map<String, dynamic> body = {
      'messaging_product': 'whatsapp',
      'pin': value,
    };
    if (dataLocalizationRegion != null &&
        dataLocalizationRegion.trim().isNotEmpty) {
      body['data_localization_region'] = dataLocalizationRegion.trim();
    }

    final url = '$fromNumberId/register';

    return executeApiCall(
      () => request.postWithResponse(url, headers, body),
      (json) => WhatsAppSuccessResponse.fromJson(json),
    );
  }

  /// De-registers the business phone number.
  Future<WhatsAppSuccessResponse> deRegister() async {
    final url = '$fromNumberId/deregister';

    return executeApiCall(
      () => request.postWithResponse(url, headers, const {}),
      (json) => WhatsAppSuccessResponse.fromJson(json),
    );
  }

  /// Enables two-step verification with a numeric PIN.
  ///
  /// Prefer [twoStepVerificationWithPin] when the PIN may start with zeros.
  Future<WhatsAppSuccessResponse> twoStepVerification(int pin) async {
    return twoStepVerificationWithPin(pin.toString().padLeft(6, '0'));
  }

  /// Enables two-step verification with a string PIN.
  Future<WhatsAppSuccessResponse> twoStepVerificationWithPin(String pin) async {
    final value = pin.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      throw ArgumentError.value(
        pin,
        'pin',
        'WhatsApp requires a 6-digit two-step verification PIN.',
      );
    }

    final Map<String, dynamic> body = {
      'pin': value,
    };

    return executeApiCall(
      () => request.postWithResponse(fromNumberId, headers, body),
      (json) => WhatsAppSuccessResponse.fromJson(json),
    );
  }
}
