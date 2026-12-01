import '../../shared/application/api_client.dart';
import '../../shared/domain/workspace.dart';
import '../application/identity_gateway.dart';
import 'bootstrap_reader.dart';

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
  Future<Workspace> loadWorkspace(String accessToken) async => readWorkspace(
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
