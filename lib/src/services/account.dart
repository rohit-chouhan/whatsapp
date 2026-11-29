import 'package:whatsapp/src/services/base_service.dart';
import '../utils/response/responses.dart';

/// A service for managing WhatsApp account-related operations such as
/// registration, blocking, and unblocking users.
class AccountService extends BaseService {
  /// Creates an instance of [AccountService].
  AccountService(super.accessToken, super.fromNumberId, super.request);

  /// Registers the number for use with Cloud API after performing backup.
  Future<WhatsAppSuccessResponse> accountMigrationRegister(
      String digitPin, String password, String backupData) async {
    final Map<String, dynamic> body = {
      'messaging_product': 'whatsapp',
      'pin': digitPin,
      'backup': {'password': password, 'data': backupData},
    };

    final url = '$fromNumberId/register';

    return executeApiCall(
      () => request.postWithResponse(url, headers, body),
      (json) => WhatsAppSuccessResponse.fromJson(json),
    );
  }

  /// Blocks users by their phone numbers.
  Future<WhatsAppBlockedUsersResponse> blockUsers(List<String>? users) async {
    final blockUsers = users
        ?.map(
          (user) => {
            'user': user,
          },
        )
        .toList();
    final Map<String, dynamic> body = {
      'messaging_product': 'whatsapp',
      'block_users': blockUsers,
    };

    final url = '$fromNumberId/block_users';

    return executeApiCall(
      () => request.postWithResponse(url, headers, body),
      (json) => WhatsAppBlockedUsersResponse.fromJson(json),
    );
  }

  /// Unblocks users by their phone numbers.
  Future<WhatsAppBlockedUsersResponse> unblockUsers(List<String>? users) async {
    final unblockUsers = users
        ?.map(
          (user) => {
            'user': user,
          },
        )
        .toList();
    final Map<String, dynamic> body = {
      'messaging_product': 'whatsapp',
      'block_users': unblockUsers,
    };

    final url = '$fromNumberId/block_users';

    return executeApiCall(
      () => request.deleteWithResponse(url, headers, body),
      (json) => WhatsAppBlockedUsersResponse.fromJson(json),
    );
  }

  /// Gets the list of blocked users.
  Future<WhatsAppGetBlockedUsersResponse> getBlockedUsers(
      int? limit, String? before, String? after) async {
    final query = <String, String>{};
    if (limit != null && limit > 0) {
      query['limit'] = limit.toString();
    }
    if (before != null && before.isNotEmpty) {
      query['before'] = before;
    }
    if (after != null && after.isNotEmpty) {
      query['after'] = after;
    }

    var url = '$fromNumberId/block_users';
    if (query.isNotEmpty) {
      url = '$url?${Uri(queryParameters: query).query}';
    }

    return executeApiCall(
      () => request.getWithResponse(url, headers),
      (json) => WhatsAppGetBlockedUsersResponse.fromJson(json),
    );
  }
}
