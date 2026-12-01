import '../../shared/application/api_client.dart';
import '../application/administration_gateway.dart';

/// [AdministrationGateway] over the SafeLab REST API.
class AdministrationApi implements AdministrationGateway {
  AdministrationApi(this._client);

  final ApiClient _client;

  static String _path(String organizationId) =>
      '/identityaccess/organizations/${Uri.encodeComponent(organizationId)}';

  static String _userPath(String organizationId, String userId) =>
      '${_path(organizationId)}/users/${Uri.encodeComponent(userId)}';

  @override
  Future<String> invite(
    String organizationId, {
    required String email,
    required String role,
    required List<String> facilityIds,
  }) async {
    final answer = await _client.send(
      ApiMethod.post,
      '${_path(organizationId)}/invitations',
      body: {
        'email': email,
        'role': role,
        'facilityIds': facilityIds,
        'resourceIds': const <String>[],
      },
    );
    final code = answer['code'];
    return code is String ? code : '';
  }

  @override
  Future<void> cancelInvitation(String organizationId, String invitationId) =>
      _client.send(
        ApiMethod.post,
        '${_path(organizationId)}/invitations/'
        '${Uri.encodeComponent(invitationId)}/cancel',
        body: const {},
      );

  @override
  Future<void> setPermissions(
    String organizationId,
    String userId,
    List<String> permissions,
  ) => _client.send(
    ApiMethod.put,
    '${_userPath(organizationId, userId)}/permissions',
    body: {'permissions': permissions},
  );

  @override
  Future<void> setAssignments(
    String organizationId,
    String userId, {
    required List<String> facilityIds,
    required List<String> resourceIds,
  }) => _client.send(
    ApiMethod.patch,
    '${_userPath(organizationId, userId)}/assignments',
    body: {'facilityIds': facilityIds, 'resourceIds': resourceIds},
  );
}
