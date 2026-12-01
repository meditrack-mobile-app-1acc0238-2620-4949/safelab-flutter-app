import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/identity_access/application/session_service.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';

import '../../support/fake_identity_gateway.dart';
import '../../support/test_users.dart';

ApiHttpException _http(int status, [String? code]) =>
    ApiHttpException(status: status, message: 'server detail', code: code);

Matcher _rejected(SignInRejection reason) =>
    throwsA(isA<SignInRejected>().having((e) => e.reason, 'reason', reason));

void main() {
  late FakeIdentityGateway gateway;
  late SessionService session;

  setUp(() {
    gateway = FakeIdentityGateway();
    session = SessionService(gateway);
  });

  group('sign-in', () {
    test('keeps the token once the user is loaded', () async {
      final workspace = await session.signIn('  ana@example.test ', 'password');

      expect(workspace?.user, same(gateway.user));
      expect(session.accessToken, 'token-1');
      expect(gateway.calls, ['login ana@example.test', 'load token-1']);
    });

    test('reports wrong credentials and inactive accounts', () async {
      gateway.loginError = _http(401, 'INVALID_CREDENTIALS');
      await expectLater(
        session.signIn('ana', 'password'),
        _rejected(SignInRejection.invalidCredentials),
      );

      gateway.loginError = _http(403, 'ACCOUNT_NOT_ACTIVE');
      await expectLater(
        session.signIn('ana', 'password'),
        _rejected(SignInRejection.accountNotActive),
      );
      expect(session.accessToken, isNull);
    });

    test('passes other login failures on', () async {
      gateway.loginError = const ApiNetworkException(NetworkProblem.dns);

      await expectLater(
        session.signIn('ana', 'password'),
        throwsA(isA<ApiNetworkException>()),
      );
      expect(gateway.calls, hasLength(1));
    });

    test('starts no session if the user cannot be loaded', () async {
      // A 401 here is not a wrong password.
      gateway.loadError = _http(401, 'INVALID_TOKEN');

      await expectLater(
        session.signIn('ana', 'password'),
        throwsA(isA<ApiHttpException>()),
      );
      expect(session.accessToken, isNull);
    });

    test('ignores an answer that arrives after signing out', () async {
      gateway.loadGate = Completer();
      final pending = session.signIn('ana', 'password');
      await pumpEventQueue();

      await session.signOut();
      gateway.loadGate!.complete();

      expect(await pending, isNull);
      expect(session.accessToken, isNull);
    });

    test('ignores an attempt replaced by a newer one', () async {
      final slow = Completer<void>();
      gateway.loginGate = slow;
      final first = session.signIn('first', 'password');
      gateway.loginGate = null;

      final second = await session.signIn('second', 'password');
      slow.complete();

      expect(second, isNotNull);
      expect(await first, isNull);
      expect(session.accessToken, 'token-1');
      expect(
        gateway.calls.where((call) => call.startsWith('load')),
        hasLength(1),
      );
    });
  });

  group('sign-out', () {
    test('forgets the token before the server answers', () async {
      await session.signIn('ana', 'password');

      final revocation = session.signOut();

      expect(session.accessToken, isNull);
      await revocation;
      expect(gateway.calls.last, 'logout token-1');
    });

    test('succeeds even if the token cannot be revoked', () async {
      await session.signIn('ana', 'password');
      gateway.logoutError = const ApiNetworkException(NetworkProblem.timeout);

      await expectLater(session.signOut(), completes);
      expect(session.accessToken, isNull);
    });

    test('does nothing without a session', () async {
      await session.signOut();

      expect(gateway.calls, isEmpty);
    });
  });

  group('refresh', () {
    setUp(() => session.signIn('ana', 'password'));

    test('loads the workspace of the session again', () async {
      gateway.user = testUser(role: 'labTechnician');

      final result = await session.refresh();

      expect((result as SessionRefreshed).workspace.user.role, 'labTechnician');
      expect(gateway.calls.last, 'load token-1');
    });

    for (final failure in [
      _http(401, 'INVALID_TOKEN'),
      _http(403, 'ACCOUNT_NOT_ACTIVE'),
    ]) {
      test('closes the session on ${failure.code}', () async {
        gateway.loadError = failure;

        final result = await session.refresh();

        expect(
          result,
          isA<SessionExpired>().having((e) => e.reason, 'reason', failure),
        );
        expect(session.accessToken, isNull);
      });
    }

    for (final failure in <Exception>[
      _http(403, 'ACCESS_DENIED'),
      _http(503),
      const ApiNetworkException(NetworkProblem.connection),
    ]) {
      test('keeps the session after $failure', () async {
        gateway.loadError = failure;

        await expectLater(session.refresh(), throwsA(same(failure)));
        expect(session.accessToken, 'token-1');
      });
    }

    test('ignores the answer of an earlier session', () async {
      gateway.loadGate = Completer();
      final pending = session.refresh();

      await session.signOut();
      gateway.loadGate!.complete();

      expect(await pending, isA<SessionRefreshDiscarded>());
    });

    test('an old rejection does not close a newer session', () async {
      final slow = Completer<void>();
      gateway.loadGate = slow;
      gateway.loadError = _http(401);
      final old = session.refresh();
      await pumpEventQueue();

      gateway.loadGate = null;
      gateway.loadError = null;
      await session.signIn('ana', 'password');
      gateway.loadError = _http(401);
      slow.complete();

      expect(await old, isA<SessionRefreshDiscarded>());
      expect(session.accessToken, 'token-2');
    });

    test('does nothing without a session', () async {
      await session.signOut();
      gateway.calls.clear();

      expect(await session.refresh(), isA<SessionRefreshDiscarded>());
      expect(gateway.calls, isEmpty);
    });
  });

  group('changes', () {
    setUp(() => session.signIn('ana', 'password'));

    test('are sent once and keep the session', () async {
      var sent = 0;

      final outcome = await session.perform(() async => sent++);

      expect(outcome, isA<ChangeSaved>());
      expect(sent, 1);
      expect(session.accessToken, 'token-1');
    });

    for (final failure in [
      _http(401, 'INVALID_TOKEN'),
      _http(403, 'ACCOUNT_NOT_ACTIVE'),
    ]) {
      test('close the session on ${failure.code}', () async {
        final outcome = await session.perform(() async => throw failure);

        expect(
          outcome,
          isA<ChangeEndedSession>().having(
            (e) => e.expiry.reason,
            'reason',
            failure,
          ),
        );
        expect(session.accessToken, isNull);
      });
    }

    for (final failure in <Exception>[
      _http(403, 'ACCESS_DENIED'),
      _http(409, 'INCIDENT_NOT_RESOLVED'),
      const ApiNetworkException(NetworkProblem.timeout),
    ]) {
      test('keep the session after $failure', () async {
        var sent = 0;

        await expectLater(
          session.perform(() async {
            sent++;
            throw failure;
          }),
          throwsA(same(failure)),
        );
        expect(sent, 1);
        expect(session.accessToken, 'token-1');
      });
    }

    test('of an earlier session are ignored', () async {
      final answer = Completer<void>();
      final pending = session.perform(() => answer.future);

      await session.signOut();
      answer.complete();

      expect(await pending, isA<ChangeDiscarded>());
    });

    test('are not sent without a session', () async {
      await session.signOut();
      var sent = 0;

      expect(await session.perform(() async => sent++), isA<ChangeDiscarded>());
      expect(sent, 0);
    });
  });
}
