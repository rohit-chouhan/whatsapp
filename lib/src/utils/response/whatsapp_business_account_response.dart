import 'whatsapp_base_response.dart';

class WhatsAppBusinessAccountResponse extends WhatsAppBaseResponse {
  final String? _about;
  final String? _address;
  final String? _description;
  final String? _email;
  final String? _profilePictureUrl;
  final String? _vertical;
  final List<String> _websites;

  WhatsAppBusinessAccountResponse({
    required Map<String, dynamic> fullResponse,
    String? about,
    String? address,
    String? description,
    String? email,
    String? profilePictureUrl,
    String? vertical,
    List<String>? websites,
  })  : _about = about,
        _address = address,
        _description = description,
        _email = email,
        _profilePictureUrl = profilePictureUrl,
        _vertical = vertical,
        _websites = websites ?? [],
        super(fullResponse);

  /// Factory constructor to create response from JSON.
  factory WhatsAppBusinessAccountResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> data = json;

    final rawData = json['data'];
    if (rawData is List && rawData.isNotEmpty && rawData.first is Map) {
      data = Map<String, dynamic>.from(rawData.first as Map);
    } else if (rawData is Map) {
      data = Map<String, dynamic>.from(rawData);
    }

    return WhatsAppBusinessAccountResponse(
      fullResponse: json,
      about: data['about']?.toString(),
      address: data['address']?.toString(),
      description: data['description']?.toString(),
      email: data['email']?.toString(),
      profilePictureUrl: data['profile_picture_url']?.toString(),
      vertical: data['vertical']?.toString(),
      websites: (data['websites'] as List<dynamic>?)
              ?.map((website) => website.toString())
              .toList() ??
          [],
    );
  }

  /// Checks if the business account information was retrieved successfully.
  @override
  bool isSuccess() => getFullResponse()['error'] == null;

  String getAbout() => _about ?? '';
  String getAddress() => _address ?? '';
  String getDescription() => _description ?? '';
  String getEmail() => _email ?? '';
  String getProfilePictureUrl() => _profilePictureUrl ?? '';
  String getVertical() => _vertical ?? '';
  List<String> getWebsites() => _websites;
}
