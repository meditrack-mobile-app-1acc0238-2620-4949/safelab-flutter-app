import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import '../support/app_robot.dart';
import '../support/fake_api_client.dart';
import '../support/fake_identity_gateway.dart';
import '../support/fake_offline_cache.dart';
import '../support/test_data.dart';
import '../support/test_users.dart';

const _acknowledge =
    'POST /alertsincidents/alerts/A/acknowledge '
    '{"notes":"Acknowledged from SafeLab Mobile"}';
const _notRefreshed = 'Saved; the list could not be updated.';

void main() {
  late FakeIdentityGateway gateway;
  late FakeApiClient api;
  late FakeOfflineCache cache;

  Future<void> start(
    WidgetTester tester, {
    String role = 'bioclinicalCoordinator',
    String tab = 'Alerts',
  }) async {
    gateway = FakeIdentityGateway(
      user: testUser(role: role),
      records: {
        ...testRecords(),
        RecordCollection.complianceRules: [
          record('r1', {'name': 'Cold chain', 'status': 'active'}),
        ],
        RecordCollection.actuators: [
          record('act-1', {
            'name': 'Cooling relay',
            'status': 'online',
            'safetyState': 'enabled',
          }),
          record('act-2', {
            'name': 'Blocked relay',
            'status': 'online',
            'safetyState': 'blocked',
          }),
        ],
      },
    );
    api = FakeApiClient();
    cache = FakeOfflineCache();
    await launchApp(tester, gateway: gateway, api: api, cache: cache);
    await signIn(tester);
    if (tab.isNotEmpty) await openTab(tester, tab);
  }

  final actionsOfA = find.byTooltip('Actions for Alert A');

  Future<void> choose(WidgetTester tester, Finder menu, String action) async {
    await tapAndSettle(tester, menu);
    await tapAndSettle(tester, find.text(action).last);
  }

  /// Makes the server answer newer data once a change is accepted.
  void saveAcknowledgement() => api.onSaved = () => gateway.records = {
    ...gateway.records,
    RecordCollection.alerts: [alert('A', 'acknowledged')],
  };

  testWidgets('offers a coordinator every action of an active alert', (
    tester,
  ) async {
    await start(tester);

    await tapAndSettle(tester, actionsOfA);

    expect(find.text('Acknowledge'), findsWidgets);
    expect(find.text('Resolve alert'), findsOneWidget);
    expect(find.text('Escalate'), findsOneWidget);
    // A resolved alert has none.
    expect(find.byTooltip('Actions for Alert C'), findsNothing);
  });

  testWidgets('offers a technician only to escalate', (tester) async {
    await start(tester, role: 'labTechnician');

    expect(find.text('Acknowledge alerts'), findsNothing);
    await tapAndSettle(tester, actionsOfA);
    expect(find.text('Escalate'), findsOneWidget);
    expect(find.text('Resolve alert'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tapAndSettle(
      tester,
      find.widgetWithText(OutlinedButton, 'Incidents'),
    );
    expect(find.text('Door left open'), findsOneWidget);
    expect(find.text('Actions'), findsNothing);
    expect(api.requests, isEmpty);
  });

  testWidgets('sends the change once and then loads the data again', (
    tester,
  ) async {
    await start(tester);
    saveAcknowledgement();
    final loads = gateway.loads;

    await choose(tester, actionsOfA, 'Acknowledge');

    expect(api.requests, [_acknowledge]);
    expect(gateway.loads, loads + 1);
    expect(find.text('Acknowledged'), findsOneWidget);
    expect(find.text(_notRefreshed), findsNothing);
  });

  testWidgets('sends nothing else while a change is on its way', (
    tester,
  ) async {
    await start(tester);
    api.gate = Completer();

    await tapAndSettle(tester, actionsOfA);
    await tester.tap(find.text('Acknowledge').last);
    // The progress bar keeps moving, so the screen does not settle.
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byTooltip('Actions for Alert D'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Acknowledge').last, warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Resolve alert'), findsNothing);
    expect(api.requests, hasLength(1));

    api.gate!.complete();
    await tester.pumpAndSettle();
    expect(api.requests, hasLength(1));
  });

  testWidgets('acknowledges from the panel with one tap', (tester) async {
    await start(tester);

    await tapAndSettle(
      tester,
      find.ancestor(
        of: find.text('Acknowledge').first,
        matching: find.byType(InkWell),
      ),
    );

    expect(api.requests, [_acknowledge]);
  });

  testWidgets('says it was saved when the list cannot be updated', (
    tester,
  ) async {
    await start(tester);
    api.onSaved = () => gateway.loadError = const ApiNetworkException(
      NetworkProblem.connection,
    );

    await choose(tester, actionsOfA, 'Acknowledge');

    expect(find.text(_notRefreshed), findsOneWidget);
    expect(api.requests, hasLength(1));

    // The next successful update makes the warning obsolete.
    gateway.loadError = null;
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    expect(find.text(_notRefreshed), findsNothing);
  });

  testWidgets('explains a rejected change without repeating it', (
    tester,
  ) async {
    await start(tester);
    api.error = const ApiHttpException(
      status: 409,
      message: 'Resolve the incident before closing it.',
    );

    await choose(tester, actionsOfA, 'Acknowledge');

    expect(
      find.text('Resolve the incident before closing it.'),
      findsOneWidget,
    );
    expect(find.text('Active'), findsWidgets);
    expect(api.requests, hasLength(1));
    await tapAndSettle(tester, find.byTooltip('Dismiss message'));
    expect(find.text('Resolve the incident before closing it.'), findsNothing);
  });

  testWidgets('warns that an unanswered change may have been saved', (
    tester,
  ) async {
    await start(tester);
    api.error = const ApiNetworkException(NetworkProblem.timeout);

    await choose(tester, actionsOfA, 'Acknowledge');

    expect(find.textContaining('may have been saved'), findsOneWidget);
    expect(api.requests, hasLength(1));
  });

  testWidgets('a forbidden change keeps the session', (tester) async {
    await start(tester);
    api.error = const ApiHttpException(
      status: 403,
      message: '',
      code: 'ACCESS_DENIED',
    );

    await choose(tester, actionsOfA, 'Acknowledge');

    expect(
      find.text('You do not have permission to perform this action.'),
      findsOneWidget,
    );
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('an expired session returns to sign-in', (tester) async {
    await start(tester);
    api.error = const ApiHttpException(status: 401, message: '');

    await choose(tester, actionsOfA, 'Acknowledge');

    expect(find.byKey(const Key('signInButton')), findsOneWidget);
    expect(find.textContaining('has expired'), findsOneWidget);
    expect(cache.userId, isNull);
  });

  testWidgets('changes the status of an incident', (tester) async {
    await start(tester);
    await tapAndSettle(
      tester,
      find.widgetWithText(OutlinedButton, 'Incidents'),
    );

    await choose(
      tester,
      find.byTooltip('Actions for Door left open'),
      'Investigate',
    );

    expect(
      api.requests.single,
      startsWith('POST /alertsincidents/incidents/i1/investigate '),
    );
  });

  testWidgets('lets the manager pause a rule', (tester) async {
    await start(tester, role: 'organizationAdmin', tab: 'More');
    await tapAndSettle(tester, find.text('Environmental compliance'));

    await choose(
      tester,
      find.byTooltip('Actions for Cold chain'),
      'Pause rule',
    );

    expect(api.requests, [
      'PATCH /environmentalcompliance/rules/r1 {"status":"paused"}',
    ]);
  });

  group('remote commands', () {
    Future<void> openRemote(WidgetTester tester, String role) async {
      await start(tester, role: role, tab: 'More');
      await tapAndSettle(tester, find.text('Remote control'));
    }

    final panel = find.text('Authorized remote commands');
    final device = find.text('Confirm before simulating a command');

    testWidgets('need the permission to execute them', (tester) async {
      // Even the manager only sees the devices.
      await openRemote(tester, 'organizationAdmin');

      expect(find.text('Cooling relay'), findsOneWidget);
      expect(panel, findsNothing);
    });

    testWidgets('are sent only after confirming', (tester) async {
      await start(tester, role: 'maintenanceOperator', tab: 'More');
      gateway.user = testUser(
        role: 'maintenanceOperator',
        permissions: {
          ...defaultPermissions['maintenanceOperator']!,
          'actuation.execute',
        },
      );
      await tapAndSettle(tester, find.text('Remote control'));

      expect(panel, findsOneWidget);
      // Only the device that accepts commands.
      expect(device, findsOneWidget);
      await tapAndSettle(tester, device);
      await tapAndSettle(tester, find.text('Cancel'));
      await tapAndSettle(tester, device);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(panel, findsOneWidget);
      expect(api.requests, isEmpty);

      await tapAndSettle(tester, device);
      await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'STOP'));
      await tapAndSettle(tester, find.byKey(const Key('confirmCommand')));

      expect(find.byType(AlertDialog), findsNothing);
      expect(api.requests, [
        'POST /remoteactuation/actuators/act-1/commands {"command":"Stop"}',
      ]);
    });
  });
}
