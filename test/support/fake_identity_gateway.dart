import 'dart:async';

import 'package:safelab_flutter_app/identity_access/application/identity_gateway.dart';
import 'package:safelab_flutter_app/shared/domain/data_record.dart';
import 'package:safelab_flutter_app/shared/domain/session_user.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import 'test_data.dart';
import 'test_users.dart';

/// Simulated identity endpoints. Nothing leaves the test.
class FakeIdentityGateway implements IdentityGateway {
  FakeIdentityGateway({
    SessionUser? user,
    Map<RecordCollection, List<DataRecord>>? records,
  }) : user = user ?? testUser(),
       records = records ?? testRecords();

  /// What the next loads answer. Tests change them to simulate newer data.
  SessionUser user;
  Map<RecordCollection, List<DataRecord>> records;
  Exception? loginError;
  Exception? loadError;
  Exception? logoutError;

  /// While set, the next answers wait until it is completed.
  Completer<void>? loginGate;
  Completer<void>? loadGate;

  /// Calls received, in order.
  final calls = <String>[];
  var _sessions = 0;

  /// Number of loads requested so far.
  int get loads => calls.where((call) => call.startsWith('load')).length;

  @override
  Future<String> login(String identifier, String password) async {
    calls.add('login $identifier');
    await loginGate?.future;
    if (loginError != null) throw loginError!;
    return 'token-${++_sessions}';
  }

  @override
  Future<Workspace> loadWorkspace(String accessToken) async {
    calls.add('load $accessToken');
    await loadGate?.future;
    if (loadError != null) throw loadError!;
    return testWorkspace(user: user, records: records);
  }

  @override
  Future<void> logout(String accessToken) async {
    calls.add('logout $accessToken');
    if (logoutError != null) throw logoutError!;
  }
}
