import 'package:whatsapp/src/services/base_service.dart';
import 'package:whatsapp/src/utils/response/whatsapp_business_account_response.dart';
import 'package:whatsapp/src/utils/response/whatsapp_success_response.dart';

class BusinessService extends BaseService {
  BusinessService(super.accessToken, super.fromNumberId, super.request);

  /// Gets the business profile details.
  ///
  /// [scope] The fields to request, for example `["name", "email"]`.
  Future<WhatsAppBusinessAccountResponse> getBusinessProfile(
      List<String>? scope) async {
    const defaultFields =
        'about,address,description,email,profile_picture_url,websites,vertical';
    final fields =
        scope == null || scope.isEmpty ? defaultFields : scope.join(',');

    final query = Uri(queryParameters: {'fields': fields}).query;
    final url = '$fromNumberId/whatsapp_business_profile?$query';

    return executeApiCall(
      () => request.getWithResponse(url, headers),
      (json) => WhatsAppBusinessAccountResponse.fromJson(json),
    );
  }

  /// Updates the business profile details.
  Future<WhatsAppSuccessResponse> updateBusinessProfile(
    String? about,
    String? address,
    String? description,
    String? industry,
    String? email,
    List<String>? websites,
    String? profilePictureHandle,
  ) async {
    final Map<String, dynamic> body = {
      'messaging_product': 'whatsapp',
    };

    if (about != null) body['about'] = about;
    if (address != null) body['address'] = address;
    if (description != null) body['description'] = description;
    if (industry != null) body['vertical'] = industry;
    if (email != null) body['email'] = email;
    if (websites != null) body['websites'] = websites;
    if (profilePictureHandle != null && profilePictureHandle.isNotEmpty) {
      body['profile_picture_handle'] = profilePictureHandle;
    }

    final url = '$fromNumberId/whatsapp_business_profile';

    return executeApiCall(
      () => request.postWithResponse(url, headers, body),
      (json) => WhatsAppSuccessResponse.fromJson(json),
    );
  }
}
