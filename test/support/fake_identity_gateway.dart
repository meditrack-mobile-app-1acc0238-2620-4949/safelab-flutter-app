import 'dart:async';

import 'package:safelab_flutter_app/identity_access/application/identity_gateway.dart';
import 'package:safelab_flutter_app/shared/domain/session_user.dart';

import 'test_users.dart';

/// Simulated identity endpoints. Nothing leaves the test.
class FakeIdentityGateway implements IdentityGateway {
  FakeIdentityGateway({SessionUser? user}) : user = user ?? testUser();

  SessionUser user;
  Exception? loginError;
  Exception? loadError;
  Exception? logoutError;

  /// While set, the next answers wait until it is completed.
  Completer<void>? loginGate;
  Completer<void>? loadGate;

  /// Calls received, in order.
  final calls = <String>[];
  var _sessions = 0;

  @override
  Future<String> login(String identifier, String password) async {
    calls.add('login $identifier');
    await loginGate?.future;
    if (loginError != null) throw loginError!;
    return 'token-${++_sessions}';
  }

  @override
  Future<SessionUser> loadUser(String accessToken) async {
    calls.add('load $accessToken');
    await loadGate?.future;
    if (loadError != null) throw loadError!;
    return user;
  }

  @override
  Future<void> logout(String accessToken) async {
    calls.add('logout $accessToken');
    if (logoutError != null) throw logoutError!;
  }
}
