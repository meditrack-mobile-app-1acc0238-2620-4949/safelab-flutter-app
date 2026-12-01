import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/identity_access/domain/permission_catalog.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';
import 'package:safelab_flutter_app/shared/domain/data_record.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import '../support/app_robot.dart';
import '../support/fake_api_client.dart';
import '../support/fake_identity_gateway.dart';
import '../support/test_data.dart';
import '../support/test_users.dart';

const _tick = Duration(seconds: 15);

DataRecord _own(String id, String company, Map<String, Object?> fields) =>
    record(id, {'organizationId': company, ...fields});

Map<RecordCollection, List<DataRecord>> _platformRecords() => {
  RecordCollection.organizations: [
    record('org-1', {
      'name': 'First Lab',
      'ruc': '20111111111',
      'city': 'Lima',
      'segment': 'laboratory',
      'status': 'active',
    }),
    record('org-2', {'name': 'Second Lab', 'city': 'Cusco'}),
  ],
  RecordCollection.users: [
    _own('u1', 'org-1', {
      'fullName': 'Carlos Mendoza',
      'email': 'carlos@example.test',
      'username': 'carlos',
      'role': 'labTechnician',
      'status': 'active',
      'resourceIds': ['a1'],
    }),
  ],
  RecordCollection.facilities: [
    _own('fac-1', 'org-1', {'name': 'First Room'}),
    _own('fac-2', 'org-2', {'name': 'Second Room'}),
  ],
  RecordCollection.assets: [
    _own('a1', 'org-1', {
      'name': 'Reagent Freezer',
      'category': 'Cold Storage',
      'facilityId': 'fac-1',
      'status': 'compliant',
    }),
    _own('a2', 'org-2', {'name': 'Other Freezer'}),
  ],
  RecordCollection.sensors: [
    _own('s1', 'org-1', {
      'name': 'Freezer probe',
      'code': 'SEN-1',
      'unit': '°C',
      'min': 2,
      'max': 8,
      'value': 4,
      'status': 'normal',
    }),
  ],
  RecordCollection.alerts: [
    _own('al1', 'org-1', {'title': 'Warm freezer', 'status': 'active'}),
  ],
  RecordCollection.subscriptions: [
    _own('sub-1', 'org-1', {
      'plan': 'SafeLab Business',
      'monthlyCost': 118,
      'includedSeats': 10,
      'additionalSeats': 2,
      'status': 'active',
    }),
  ],
  RecordCollection.invoices: const [],
};

void main() {
  late FakeIdentityGateway gateway;
  late FakeApiClient api;

  Future<void> start(WidgetTester tester) async {
    final records = _platformRecords();
    final subscription = records[RecordCollection.subscriptions]!.single;
    records[RecordCollection.subscriptions] = [
      DataRecord({
        ...subscription.fields,
        'invoices': [
          {'id': 'r1', 'number': 'SL-202612', 'amount': 118, 'status': 'paid'},
        ],
      }),
    ];
    gateway = FakeIdentityGateway(
      user: testUser(
        role: 'platformAdmin',
        permissions: allPermissions.toSet(),
      ),
      records: records,
    );
    api = FakeApiClient();
    await launchApp(tester, gateway: gateway, api: api);
    await signIn(tester);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> openCompany(WidgetTester tester, [String? part]) async {
    await openTab(tester, 'Organizations');
    await tapAndSettle(tester, find.text('First Lab'));
    if (part != null) {
      await tapAndSettle(tester, find.widgetWithText(ChoiceChip, part));
    }
  }

  Future<void> viewAll(WidgetTester tester, RecordCollection collection) =>
      tapAndSettle(tester, find.byKey(Key('viewAll-${collection.name}')));

  List<String> copiedTexts(WidgetTester tester) {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return copied;
  }

  testWidgets('goes into a company and comes back step by step', (
    tester,
  ) async {
    await start(tester);
    expect(find.text('First Lab'), findsOneWidget);

    await openCompany(tester, 'Devices');
    expect(shownTitle(tester), 'First Lab');
    expect(find.text('Reagent Freezer'), findsOneWidget);
    expect(find.text('Other Freezer'), findsNothing);
    final loads = gateway.loads;
    await viewAll(tester, RecordCollection.assets);
    expect(shownTitle(tester), 'All records');
    expect(find.text('Other Freezer'), findsNothing);
    expect(gateway.loads, greaterThan(loads));

    await back(tester);
    // The chosen part of the company is still there.
    expect(find.text('Reagent Freezer'), findsOneWidget);
    await back(tester);
    expect(shownTitle(tester), 'Organizations');
    await back(tester);
    expect(shownTitle(tester), 'Overview');
  });

  testWidgets('a tab closes the open screens', (tester) async {
    await start(tester);
    await openCompany(tester, 'Operations');
    await viewAll(tester, RecordCollection.alerts);

    await openTab(tester, 'Activity & audit');

    expect(shownTitle(tester), 'Activity & audit');
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('reaches the receipts from the subscriptions', (tester) async {
    final copied = copiedTexts(tester);
    await start(tester);
    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text('Subscriptions'));
    expect(find.text('PEN 118 · Seats: 12'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('subscription-sub-1')));
    expect(find.text('PEN 118 / month'), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const Key('allInvoices')));
    expect(find.byKey(const Key('statusFilter')), findsNothing);
    await tapAndSettle(tester, find.byKey(const Key('exportCsv')));

    expect(copied.single, startsWith('"number","amount","status","dueDate"\n'));
    expect(copied.single, contains('"SL-202612","118","paid",""'));
    await back(tester);
    await back(tester);
    expect(shownTitle(tester), 'Subscriptions');
    await back(tester);
    expect(shownTitle(tester), 'Platform administration');
  });

  testWidgets('lists every account without private fields', (tester) async {
    final copied = copiedTexts(tester);
    await start(tester);
    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text('Global users'));
    expect(
      find.text('carlos@example.test · Laboratory Technician'),
      findsOneWidget,
    );

    await viewAll(tester, RecordCollection.users);
    await tapAndSettle(tester, find.byKey(const Key('exportCsv')));

    expect(
      copied.single,
      '"username","fullName","email","role","organization","status"\n'
      '"carlos","Carlos Mendoza","carlos@example.test","labTechnician","",'
      '"active"',
    );
  });

  testWidgets('changes alerts without escalating them', (tester) async {
    await start(tester);
    await openCompany(tester, 'Operations');
    await viewAll(tester, RecordCollection.alerts);
    await tapAndSettle(tester, find.byTooltip('Actions for Warm freezer'));

    expect(find.text('Escalate'), findsNothing);
    await tapAndSettle(tester, find.text('Resolve alert'));

    expect(
      api.requests.single,
      startsWith('POST /alertsincidents/alerts/al1/resolve '),
    );
  });

  testWidgets('offers the facilities of the company of the equipment', (
    tester,
  ) async {
    await start(tester);
    await openCompany(tester, 'Devices');
    await viewAll(tester, RecordCollection.assets);
    await tapAndSettle(tester, find.byTooltip('Actions for Reagent Freezer'));
    await tapAndSettle(tester, find.text('Edit'));
    expect(find.text('Responsible employee'), findsNothing);

    await tapAndSettle(tester, find.text('First Room'));
    expect(find.text('Second Room'), findsNothing);
    await back(tester);
    await tapAndSettle(tester, find.text('Save'));

    expect(api.requests.single, startsWith('PATCH /facilityassets/assets/a1 '));
    expect(api.requests.single, isNot(contains('responsible')));
  });

  testWidgets('does not send a reading the server cannot record', (
    tester,
  ) async {
    await start(tester);
    await openCompany(tester, 'Devices');
    await viewAll(tester, RecordCollection.sensors);
    await tapAndSettle(tester, find.byTooltip('Actions for Freezer probe'));
    await tapAndSettle(tester, find.text('Configure / reading'));

    await tester.enterText(
      find.widgetWithText(TextField, 'Current reading'),
      '12',
    );
    await tapAndSettle(tester, find.text('Save'));

    expect(find.textContaining('from a platform account'), findsOneWidget);
    expect(api.requests, isEmpty);
  });

  testWidgets('says why an update failed, without a retry button', (
    tester,
  ) async {
    await start(tester);
    gateway.loadError = const ApiHttpException(
      status: 500,
      message: 'Server failure.',
    );
    await tester.pump(_tick);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('syncError')), findsOneWidget);
    expect(find.byKey(const Key('syncRetry')), findsNothing);
    expect(find.text('First Lab'), findsOneWidget);

    gateway.loadError = null;
    await tester.pump(_tick);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('syncError')), findsNothing);
  });

  testWidgets('shows fixed settings that cannot be edited', (tester) async {
    await start(tester);
    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text('Settings'));

    expect(find.textContaining('is disabled'), findsOneWidget);
    expect(find.text('America/Lima'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(api.requests, isEmpty);
  });

  testWidgets('closes a company that disappears', (tester) async {
    await start(tester);
    await openCompany(tester, 'Devices');
    await viewAll(tester, RecordCollection.assets);

    gateway.records = {
      ...gateway.records,
      RecordCollection.organizations: [
        record('org-2', {'name': 'Second Lab'}),
      ],
    };
    await tester.pump(_tick);
    await tester.pumpAndSettle();

    expect(shownTitle(tester), 'Organizations');
    expect(find.text('Second Lab'), findsOneWidget);
  });

  testWidgets('the profile leads to the subscriptions', (tester) async {
    await start(tester);
    await tapAndSettle(tester, find.byTooltip('Open my profile'));

    await tapAndSettle(tester, find.text('Subscription & billing'));

    expect(shownTitle(tester), 'Subscriptions');
  });

  testWidgets('fits a narrow phone with text at 200 %', (tester) async {
    await start(tester);
    tester.view.physicalSize = const Size(360, 6000);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await openCompany(tester);
    for (final part in ['Users', 'Devices', 'Billing', 'Operations']) {
      await tapAndSettle(tester, find.widgetWithText(ChoiceChip, part));
      expect(tester.takeException(), isNull, reason: part);
    }
  });
}
