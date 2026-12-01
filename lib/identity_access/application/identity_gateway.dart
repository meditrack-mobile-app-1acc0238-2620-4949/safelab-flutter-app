import '../../shared/domain/workspace.dart';

/// Port to the identity endpoints of the SafeLab API.
///
/// Calls fail with an `ApiException` when the server rejects them or cannot be
/// reached.
abstract interface class IdentityGateway {
  /// Opens a session and returns its access token.
  Future<String> login(String identifier, String password);

  /// Loads the user of [accessToken], with their effective permissions and the
  /// records they may read.
  Future<Workspace> loadWorkspace(String accessToken);

  /// Revokes [accessToken] on the server.
  Future<void> logout(String accessToken);
}
