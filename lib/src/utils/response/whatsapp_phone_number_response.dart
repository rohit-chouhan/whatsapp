import 'whatsapp_base_response.dart';

/// Details about the WhatsApp Business phone number used by the client.
class WhatsAppPhoneNumberResponse extends WhatsAppBaseResponse {
  final String _id;
  final String _displayPhoneNumber;
  final String _verifiedName;
  final String _qualityRating;
  final String _platformType;
  final String _codeVerificationStatus;
  final String _nameStatus;
  final bool _isOfficialBusinessAccount;
  final Map<String, dynamic> _throughput;
  final Map<String, dynamic> _webhookConfiguration;

  /// Creates a phone number response.
  WhatsAppPhoneNumberResponse({
    required String id,
    required String displayPhoneNumber,
    required String verifiedName,
    required String qualityRating,
    required String platformType,
    required String codeVerificationStatus,
    required String nameStatus,
    required bool isOfficialBusinessAccount,
    required Map<String, dynamic> throughput,
    required Map<String, dynamic> webhookConfiguration,
    required Map<String, dynamic> fullResponse,
  })  : _id = id,
        _displayPhoneNumber = displayPhoneNumber,
        _verifiedName = verifiedName,
        _qualityRating = qualityRating,
        _platformType = platformType,
        _codeVerificationStatus = codeVerificationStatus,
        _nameStatus = nameStatus,
        _isOfficialBusinessAccount = isOfficialBusinessAccount,
        _throughput = throughput,
        _webhookConfiguration = webhookConfiguration,
        super(fullResponse);

  /// Parses a phone number response.
  factory WhatsAppPhoneNumberResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> data = json;
    if (json['data'] is List &&
        (json['data'] as List).isNotEmpty &&
        (json['data'] as List).first is Map) {
      data = Map<String, dynamic>.from((json['data'] as List).first as Map);
    }

    final throughput = data['throughput'];
    final webhook = data['webhook_configuration'];
    return WhatsAppPhoneNumberResponse(
      id: data['id']?.toString() ?? '',
      displayPhoneNumber: data['display_phone_number']?.toString() ?? '',
      verifiedName: data['verified_name']?.toString() ?? '',
      qualityRating: data['quality_rating']?.toString() ?? '',
      platformType: data['platform_type']?.toString() ?? '',
      codeVerificationStatus:
          data['code_verification_status']?.toString() ?? '',
      nameStatus: data['name_status']?.toString() ?? '',
      isOfficialBusinessAccount: data['is_official_business_account'] == true,
      throughput:
          throughput is Map ? Map<String, dynamic>.from(throughput) : const {},
      webhookConfiguration:
          webhook is Map ? Map<String, dynamic>.from(webhook) : const {},
      fullResponse: json,
    );
  }

  String getId() => _id;
  String getDisplayPhoneNumber() => _displayPhoneNumber;
  String getVerifiedName() => _verifiedName;
  String getQualityRating() => _qualityRating;
  String getPlatformType() => _platformType;
  String getCodeVerificationStatus() => _codeVerificationStatus;
  String getNameStatus() => _nameStatus;
  bool isOfficialBusinessAccount() => _isOfficialBusinessAccount;
  Map<String, dynamic> getThroughput() => _throughput;
  Map<String, dynamic> getWebhookConfiguration() => _webhookConfiguration;

  @override
  bool isSuccess() => _id.isNotEmpty || _displayPhoneNumber.isNotEmpty;
}
