import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';
import 'package:safelab_flutter_app/shared/application/offline_data.dart';
import 'package:safelab_flutter_app/shared/domain/session_user.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import '../../support/fake_offline_cache.dart';
import '../../support/test_data.dart';
import '../../support/test_users.dart';

void main() {
  final saved = DateTime(2026, 11, 30, 9, 15);
  late FakeOfflineCache cache;
  late OfflineData offline;

  setUp(() {
    cache = FakeOfflineCache();
    offline = OfflineData(cache, now: () => saved);
  });

  test('keeps only sensors, equipment and alerts, without secrets', () async {
    await offline.remember(
      testWorkspace(
        records: {
          ...testRecords(),
          RecordCollection.sensors: [
            record('s', {
              'name': 'Probe',
              'token': 'secret',
              'owner': {'name': 'Ana', 'password': 'secret'},
            }),
          ],
        },
      ),
    );

    expect(cache.userId, 'user-test');
    expect(cache.copy!.syncedAt, saved);
    expect(cache.copy!.records.keys, {
      RecordCollection.sensors,
      RecordCollection.assets,
      RecordCollection.alerts,
    });
    expect(cache.copy!.records[RecordCollection.sensors]!.single.fields, {
      'id': 's',
      'name': 'Probe',
      'owner': {'name': 'Ana'},
    });
  });

  test('gives back only what the user may still see', () async {
    await offline.remember(testWorkspace());

    final copy = await offline.recall(
      testWorkspace(
        user: testUser(permissions: {Permissions.sensorsView}),
        records: const {},
      ),
    );

    expect(copy!.offlineSince, saved);
    expect(copy.of(RecordCollection.sensors), hasLength(3));
    expect(copy.of(RecordCollection.assets), isEmpty);
    expect(copy.of(RecordCollection.alerts), isEmpty);
  });

  test('gives nothing to another user', () async {
    await offline.remember(testWorkspace());
    const other = SessionUser(id: 'other', role: 'labTechnician');

    expect(await offline.recall(const Workspace(user: other)), isNull);
  });

  test('forgets the copy', () async {
    await offline.remember(testWorkspace());

    await offline.forget();

    expect(await offline.recall(testWorkspace()), isNull);
  });

  test('goes on without storage', () async {
    final errors = <Object>[];
    offline = OfflineData(cache, onError: errors.add);
    cache.failure = StateError('no database');

    await offline.remember(testWorkspace());
    expect(await offline.recall(testWorkspace()), isNull);
    await offline.forget();

    expect(errors, hasLength(3));
  });

  test('only a failed connection brings the copy', () {
    for (final problem in NetworkProblem.values) {
      expect(isConnectionFailure(ApiNetworkException(problem)), isTrue);
    }
    for (final status in [502, 503, 504]) {
      expect(
        isConnectionFailure(ApiHttpException(status: status, message: '')),
        isTrue,
      );
    }
    for (final status in [400, 401, 403, 409, 500]) {
      expect(
        isConnectionFailure(ApiHttpException(status: status, message: '')),
        isFalse,
      );
    }
  });
}
