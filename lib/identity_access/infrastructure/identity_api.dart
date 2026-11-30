import '../../shared/application/api_client.dart';
import '../../shared/domain/session_user.dart';
import '../application/identity_gateway.dart';

/// [IdentityGateway] over the SafeLab REST API.
class IdentityApi implements IdentityGateway {
  IdentityApi(this._client);

  final ApiClient _client;

  @override
  Future<String> login(String identifier, String password) async {
    final response = await _client.send(
      ApiMethod.post,
      '/auth/login',
      body: {'identifier': identifier, 'password': password},
      authorized: false,
    );
    final token = response['accessToken'];
    if (token is! String || token.trim().isEmpty) {
      throw const FormatException('The login answer has no access token.');
    }
    return token;
  }

  @override
  Future<SessionUser> loadUser(String accessToken) async => readSessionUser(
    await _client.send(
      ApiMethod.get,
      '/integration/bootstrap',
      tokenOverride: accessToken,
    ),
  );

  @override
  Future<void> logout(String accessToken) => _client.send(
    ApiMethod.post,
    '/auth/logout',
    authorized: false,
    tokenOverride: accessToken,
  );
}

/// Reads the signed-in user from the answer of `/integration/bootstrap`.
SessionUser readSessionUser(Map<String, dynamic> bootstrap) {
  final user = bootstrap['currentUser'];
  if (user is! Map<String, dynamic>) {
    throw const FormatException('The bootstrap has no current user.');
  }
  String text(String key) => '${user[key] ?? ''}';

  final id = text('id');
  final role = text('role');
  if (id.isEmpty || role.isEmpty) {
    throw const FormatException('The current user has no id or role.');
  }
  final permissions = user['effectivePermissions'];
  return SessionUser(
    id: id,
    role: role,
    username: text('username'),
    email: text('email'),
    firstName: text('firstName'),
    lastName: text('lastName'),
    phone: text('phone'),
    age: text('age'),
    city: text('city'),
    jobTitle: text('jobTitle'),
    organizationName: _organizationName(bootstrap, text('organizationId')),
    permissions: permissions is List
        ? Set.unmodifiable(permissions.whereType<String>())
        : const {},
  );
}

String _organizationName(Map<String, dynamic> bootstrap, String id) {
  final organizations = bootstrap['organizations'];
  if (organizations is List) {
    for (final organization in organizations) {
      if (organization is Map && organization['id'] == id) {
        return '${organization['name'] ?? ''}';
      }
    }
  }
  return 'SafeLab Platform';
}
