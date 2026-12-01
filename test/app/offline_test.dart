import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';

import '../support/app_robot.dart';
import '../support/fake_identity_gateway.dart';
import '../support/fake_offline_cache.dart';
import '../support/test_data.dart';

const _tick = Duration(seconds: 15);
const _noConnection = ApiNetworkException(NetworkProblem.connection);

void main() {
  late FakeIdentityGateway gateway;
  late FakeOfflineCache cache;

  Future<void> start(WidgetTester tester) async {
    gateway = FakeIdentityGateway();
    cache = FakeOfflineCache();
    await launchApp(tester, gateway: gateway, cache: cache);
    await signIn(tester);
  }

  Future<void> wait(WidgetTester tester) async {
    await tester.pump(_tick);
    await tester.pumpAndSettle();
  }

  final banner = find.textContaining('No connection. Data saved on');

  testWidgets('removes the copy of an earlier run at startup', (tester) async {
    final left = FakeOfflineCache()..userId = 'someone';

    await launchApp(tester, cache: left);

    expect(left.userId, isNull);
  });

  testWidgets('shows the copy and its date while the connection fails', (
    tester,
  ) async {
    await start(tester);
    await openTab(tester, 'Alerts');
    expect(find.text('Actions'), findsWidgets);
    expect(find.text('Acknowledge alerts'), findsOneWidget);

    gateway.loadError = _noConnection;
    await wait(tester);

    expect(banner, findsOneWidget);
    expect(find.byKey(const Key('syncRetry')), findsOneWidget);
    expect(find.text('Alert A'), findsWidgets);
    expect(find.text('Actions'), findsNothing);
    expect(find.text('Acknowledge alerts'), findsNothing);

    gateway.loadError = null;
    await wait(tester);

    expect(banner, findsNothing);
    expect(find.text('Actions'), findsWidgets);
  });

  testWidgets('shows what the copy holds', (tester) async {
    await start(tester);
    await openTab(tester, 'Sensors');
    cache.copy!.records.values.first.add(sensor('9', 'Saved on the device'));

    gateway.loadError = _noConnection;
    await wait(tester);

    expect(find.text('Saved on the device'), findsOneWidget);
  });

  testWidgets('does not use the copy for a rejected request', (tester) async {
    await start(tester);

    gateway.loadError = const ApiHttpException(status: 403, message: '');
    await wait(tester);

    expect(banner, findsNothing);
    expect(find.byKey(const Key('syncRetry')), findsOneWidget);
  });

  testWidgets('removes the copy when signing out', (tester) async {
    await start(tester);
    expect(cache.userId, 'user-test');

    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text('Sign out'));

    expect(cache.userId, isNull);
    expect(cache.copy, isNull);
  });

  testWidgets('removes the copy when the session is no longer valid', (
    tester,
  ) async {
    await start(tester);

    gateway.loadError = const ApiHttpException(status: 401, message: '');
    await wait(tester);

    expect(find.byKey(const Key('signInButton')), findsOneWidget);
    expect(cache.userId, isNull);
  });
}
