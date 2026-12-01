import '../../shared/application/api_exception.dart';
import '../../shared/domain/workspace.dart';
import 'identity_gateway.dart';

enum SignInRejection { invalidCredentials, accountNotActive }

/// The server did not accept the credentials of a sign-in.
class SignInRejected implements Exception {
  const SignInRejected(this.reason);

  final SignInRejection reason;
}

/// Outcome of [SessionService.refresh].
sealed class SessionRefresh {
  const SessionRefresh();
}

final class SessionRefreshed extends SessionRefresh {
  const SessionRefreshed(this.workspace);

  final Workspace workspace;
}

/// The server no longer accepts the session, which has been closed.
final class SessionExpired extends SessionRefresh {
  const SessionExpired(this.reason);

  final ApiHttpException reason;
}

/// There was no session, or it changed while the answer was on its way.
final class SessionRefreshDiscarded extends SessionRefresh {
  const SessionRefreshDiscarded();
}

/// Outcome of [SessionService.perform].
sealed class ChangeOutcome {
  const ChangeOutcome();
}

final class ChangeSaved extends ChangeOutcome {
  const ChangeSaved();
}

/// The server rejected the change because the session is over. It was closed.
final class ChangeEndedSession extends ChangeOutcome {
  const ChangeEndedSession(this.expiry);

  final SessionExpired expiry;
}

/// There was no session, or it changed while the request was on its way.
final class ChangeDiscarded extends ChangeOutcome {
  const ChangeDiscarded();
}

/// Owns the session. The access token lives only in the memory of this object.
///
/// Every sign-in and sign-out starts a new revision, so that an answer that
/// belongs to an earlier session is ignored.
class SessionService {
  SessionService(this._gateway);

  final IdentityGateway _gateway;
  String? _accessToken;
  int _revision = 0;

  /// `null` while signed out.
  String? get accessToken => _accessToken;

  /// Signs in and loads the workspace. The session starts only if both
  /// succeed.
  ///
  /// Returns `null` if a later sign-in or sign-out made this attempt obsolete.
  /// Throws [SignInRejected] if the credentials are not accepted, and any other
  /// failure as it happens.
  Future<Workspace?> signIn(String identifier, String password) async {
    final revision = ++_revision;
    _accessToken = null;
    final token = await _login(identifier.trim(), password);
    if (revision != _revision) return null;
    final workspace = await _gateway.loadWorkspace(token);
    if (revision != _revision) return null;
    _accessToken = token;
    return workspace;
  }

  /// Closes the session at once, without waiting for the network, and then asks
  /// the server to revoke its token.
  Future<void> signOut() async {
    final token = _close();
    if (token == null) return;
    try {
      await _gateway.logout(token);
    } on Exception {
      // The session is already closed here; the token will expire on its own.
    }
  }

  /// Loads the workspace of the active session again, which brings changes of
  /// data and of permissions.
  ///
  /// Closes the session if the server no longer accepts it. Other failures are
  /// thrown and keep the session.
  Future<SessionRefresh> refresh() async {
    final token = _accessToken;
    final revision = _revision;
    if (token == null) return const SessionRefreshDiscarded();
    try {
      final workspace = await _gateway.loadWorkspace(token);
      if (revision != _revision) return const SessionRefreshDiscarded();
      return SessionRefreshed(workspace);
    } on Exception catch (error) {
      if (revision != _revision) return const SessionRefreshDiscarded();
      if (error is ApiHttpException && _endsSession(error)) {
        _close();
        return SessionExpired(error);
      }
      rethrow;
    }
  }

  /// Sends a change in the name of the active session. It is never repeated.
  ///
  /// Closes the session if the server no longer accepts it. Other failures are
  /// thrown and keep the session.
  Future<ChangeOutcome> perform(Future<void> Function() change) async {
    final revision = _revision;
    if (_accessToken == null) return const ChangeDiscarded();
    try {
      await change();
      return revision == _revision
          ? const ChangeSaved()
          : const ChangeDiscarded();
    } on Exception catch (error) {
      if (revision != _revision) return const ChangeDiscarded();
      if (error is ApiHttpException && _endsSession(error)) {
        _close();
        return ChangeEndedSession(SessionExpired(error));
      }
      rethrow;
    }
  }

  Future<String> _login(String identifier, String password) async {
    try {
      return await _gateway.login(identifier, password);
    } on ApiHttpException catch (error) {
      switch (error.status) {
        case 401:
          throw const SignInRejected(SignInRejection.invalidCredentials);
        case 403:
          throw const SignInRejected(SignInRejection.accountNotActive);
        default:
          rethrow;
      }
    }
  }

  /// Other 403 answers only deny one action and keep the session.
  static bool _endsSession(ApiHttpException error) =>
      error.status == 401 || error.code == 'ACCOUNT_NOT_ACTIVE';

  /// Forgets the token and returns it.
  String? _close() {
    final token = _accessToken;
    _accessToken = null;
    _revision++;
    return token;
  }
}
