import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import '../support/app_robot.dart';
import '../support/fake_identity_gateway.dart';
import '../support/test_data.dart';
import '../support/test_users.dart';

const _tick = Duration(seconds: 15);
const _offline = ApiNetworkException(NetworkProblem.connection);
const _banner =
    'Sync failed — retry: Could not connect to SafeLab. Check your connection and try again.';

void main() {
  late FakeIdentityGateway gateway;

  Future<void> start(WidgetTester tester, {String? tab}) async {
    gateway = FakeIdentityGateway();
    await launchApp(tester, gateway: gateway);
    await signIn(tester);
    if (tab != null) await openTab(tester, tab);
  }

  /// Lets the automatic update happen.
  Future<void> wait(WidgetTester tester) async {
    await tester.pump(_tick);
    await tester.pumpAndSettle();
  }

  void rename(String name) => gateway.records = {
    ...testRecords(),
    RecordCollection.sensors: [sensor('1', name, value: 7.5)],
  };

  Future<void> moveApp(
    WidgetTester tester,
    List<AppLifecycleState> states,
  ) async {
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
  }

  const toBackground = [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ];
  const toForeground = [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ];

  group('updates', () {
    testWidgets('every 15 seconds, keeping the search', (tester) async {
      await start(tester, tab: 'Sensors');
      await tester.enterText(find.byKey(const Key('recordSearch')), 'probe');
      await tester.pumpAndSettle();
      final loads = gateway.loads;

      rename('Renamed probe');
      await wait(tester);

      expect(gateway.loads, loads + 1);
      expect(find.text('Renamed probe'), findsOneWidget);
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('recordSearch')))
            .controller!
            .text,
        'probe',
      );
    });

    testWidgets('when navigating, but not when nothing changes', (
      tester,
    ) async {
      await start(tester);
      var loads = gateway.loads;
      Future<void> expectLoad(Future<void> Function() action) async {
        await action();
        expect(gateway.loads, ++loads);
      }

      await expectLoad(() => openTab(tester, 'More'));
      await expectLoad(
        () => tapAndSettle(tester, find.text('Facilities & assets')),
      );
      await expectLoad(
        () =>
            tapAndSettle(tester, find.widgetWithText(OutlinedButton, 'Assets')),
      );
      await expectLoad(
        () => tapAndSettle(tester, find.byTooltip('Open my profile')),
      );
      await expectLoad(() => tapAndSettle(tester, find.byTooltip('Back')));
      await expectLoad(() => openTab(tester, 'Sensors'));

      await openTab(tester, 'Sensors');
      await tapAndSettle(tester, find.text('Freezer probe'));
      await tapAndSettle(tester, find.text('Close'));
      expect(gateway.loads, loads);
    });

    testWidgets('one at a time', (tester) async {
      await start(tester);
      final loads = gateway.loads;
      gateway.loadGate = Completer();

      for (final tab in ['Sensors', 'Alerts', 'Equipment']) {
        await tester.tap(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.text(tab),
          ),
        );
        await tester.pump();
      }
      await tester.pump(_tick * 2);

      expect(gateway.loads, loads + 1);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      gateway.loadGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('stop in the background and resume on return', (tester) async {
      await start(tester, tab: 'Sensors');
      await moveApp(tester, toBackground);
      final loads = gateway.loads;

      await tester.pump(_tick * 4);
      expect(gateway.loads, loads);

      rename('Newer probe');
      await moveApp(tester, toForeground);
      await tester.pumpAndSettle();

      expect(gateway.loads, loads + 1);
      expect(find.text('Newer probe'), findsOneWidget);
      await wait(tester);
      expect(gateway.loads, loads + 2);
    });

    testWidgets('only after returning, if the session starts unseen', (
      tester,
    ) async {
      gateway = FakeIdentityGateway();
      await launchApp(tester, gateway: gateway);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      // The app leaves the screen while the sign-in is on its way.
      gateway.loadGate = Completer();
      await signIn(tester);
      await moveApp(tester, toBackground);
      gateway.loadGate!.complete();
      gateway.loadGate = null;
      await tester.pumpAndSettle();
      final loads = gateway.loads;

      await tester.pump(_tick * 3);
      expect(gateway.loads, loads);

      await moveApp(tester, toForeground);
      await tester.pumpAndSettle();
      await wait(tester);
      expect(gateway.loads, greaterThan(loads));
    });

    testWidgets('the open dialog, and close it if the record is gone', (
      tester,
    ) async {
      await start(tester, tab: 'Sensors');
      await tapAndSettle(tester, find.text('Freezer probe'));

      rename('Renamed probe');
      await wait(tester);

      final dialog = find.byType(AlertDialog);
      expect(
        find.descendant(of: dialog, matching: find.text('7.5')),
        findsOneWidget,
      );

      gateway.records = {};
      await wait(tester);

      expect(dialog, findsNothing);
      expect(find.text('No matching records'), findsOneWidget);
      gateway.records = testRecords();
      await wait(tester);
      expect(dialog, findsNothing, reason: 'it does not open again');
      expect(tester.takeException(), isNull);
    });
  });

  group('failures', () {
    testWidgets('keep the data and offer to retry', (tester) async {
      await start(tester, tab: 'Sensors');
      gateway.loadError = _offline;

      await wait(tester);

      expect(find.text(_banner), findsOneWidget);
      expect(find.text('Freezer probe'), findsOneWidget);

      gateway.loadError = null;
      rename('Recovered probe');
      await tapAndSettle(tester, find.byKey(const Key('syncRetry')));

      expect(find.byKey(const Key('syncRetry')), findsNothing);
      expect(find.text('Recovered probe'), findsOneWidget);
    });

    testWidgets('clear up with the next automatic update', (tester) async {
      await start(tester);
      gateway.loadError = _offline;
      await wait(tester);
      expect(find.byKey(const Key('syncRetry')), findsOneWidget);

      gateway.loadError = null;
      await wait(tester);

      expect(find.byKey(const Key('syncRetry')), findsNothing);
    });

    testWidgets('a denied request keeps the session', (tester) async {
      await start(tester);
      gateway.loadError = const ApiHttpException(
        status: 403,
        message: 'detail',
        code: 'ACCESS_DENIED',
      );

      await wait(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byKey(const Key('syncRetry')), findsOneWidget);
    });
  });

  group('an ended session', () {
    final reasons = {
      const ApiHttpException(status: 401, message: 'detail'):
          'Your session is invalid or has expired. Please sign in again.',
      const ApiHttpException(
        status: 403,
        message: 'detail',
        code: 'ACCOUNT_NOT_ACTIVE',
      ): 'Your account is no longer active, so you were signed out.',
    };

    reasons.forEach((error, message) {
      testWidgets('with ${error.status} returns to sign-in and says why', (
        tester,
      ) async {
        await start(tester, tab: 'Sensors');
        await tapAndSettle(tester, find.text('Freezer probe'));
        gateway.loadError = error;

        await wait(tester);

        expect(find.byKey(const Key('signInButton')), findsOneWidget);
        expect(find.byType(AlertDialog), findsNothing);
        expect(find.text(message), findsOneWidget);
        final loads = gateway.loads;
        await tester.pump(_tick * 3);
        expect(gateway.loads, loads);

        gateway.loadError = null;
        await signIn(tester);
        expect(shownTitle(tester), 'Home');
        expect(find.text(message), findsNothing);
      });
    });
  });

  group('new permissions', () {
    testWidgets('hide the open tab and move to More', (tester) async {
      await start(tester, tab: 'Sensors');
      gateway.user = testUser(
        permissions: {'dashboard.view', 'incidents.view'},
      );

      await wait(tester);

      expect(shownTabs(tester), ['Home', 'Alerts', 'More']);
      expect(shownTitle(tester), 'More');
      expect(find.text('Freezer probe'), findsNothing);
    });

    testWidgets('close a section that is no longer allowed', (tester) async {
      await start(tester, tab: 'More');
      await tapAndSettle(tester, find.text('Remote control'));
      gateway.user = testUser(permissions: {'dashboard.view'});

      await wait(tester);

      expect(shownTitle(tester), 'More');
      expect(find.byTooltip('Back'), findsNothing);
      expect(find.text('Remote control'), findsNothing);
    });

    testWidgets('add what is granted', (tester) async {
      gateway = FakeIdentityGateway(user: testUser(role: 'labTechnician'));
      await launchApp(tester, gateway: gateway);
      await signIn(tester);
      expect(shownTabs(tester), isNot(contains('Equipment')));

      gateway.user = testUser(role: 'maintenanceOperator');
      await wait(tester);

      expect(shownTabs(tester), contains('Equipment'));
      expect(shownTitle(tester), 'Home');
    });
  });

  group('signing out', () {
    testWidgets('stops the updates', (tester) async {
      await start(tester, tab: 'More');
      await tapAndSettle(tester, find.text('Sign out'));
      final loads = gateway.loads;

      await tester.pump(_tick * 3);
      await moveApp(tester, toBackground);
      await moveApp(tester, toForeground);

      expect(gateway.loads, loads);
    });

    testWidgets('ignores an answer on its way and does not wait for it', (
      tester,
    ) async {
      await start(tester);
      final slow = Completer<void>();
      gateway.loadGate = slow;
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('More'),
        ),
      );
      await tester.pump();
      await tapAndSettle(tester, find.text('Sign out'));

      // The next session updates even while the old request is pending.
      gateway.loadGate = null;
      await signIn(tester);
      final loads = gateway.loads;
      await openTab(tester, 'Sensors');
      expect(gateway.loads, loads + 1);

      rename('Stale probe');
      slow.complete();
      await tester.pumpAndSettle();

      expect(find.text('Stale probe'), findsNothing);
      expect(shownTitle(tester), 'Sensors');
      expect(tester.takeException(), isNull);
    });
  });
}
