import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';

import '../support/app_robot.dart';
import '../support/change_app.dart';

const _offline = ApiNetworkException(NetworkProblem.connection);
const _tick = Duration(seconds: 15);

void main() {
  final add = find.byKey(const Key('addRecord'));
  final save = find.byKey(const Key('saveEntry'));
  final name = find.byKey(const Key('entryName'));
  final note = find.byKey(const Key('entryNote'));

  Future<void> fill(
    WidgetTester tester,
    String title, [
    String description = '',
  ]) async {
    await tester.enterText(name, title);
    await tester.enterText(note, description);
    await tester.pumpAndSettle();
  }

  testWidgets('a technician can only open incidents', (tester) async {
    await ChangeApp.start(tester, role: 'labTechnician');

    await openTab(tester, 'Sensors');
    expect(add, findsNothing);
    await openAssets(tester);
    expect(add, findsNothing);
    expect(find.text('Actions'), findsNothing);
    await openTab(tester, 'Alerts');
    expect(find.text('Create incident'), findsOneWidget);
  });

  testWidgets('the manager registers equipment with a responsible', (
    tester,
  ) async {
    final app = await ChangeApp.start(tester);
    await openAssets(tester);
    await tapAndSettle(tester, add);

    await tapAndSettle(tester, save);
    expect(
      find.text('Enter a name and select an assigned facility.'),
      findsOneWidget,
    );
    await fill(tester, 'ab');
    await tapAndSettle(tester, save);
    expect(
      find.text('The name must have 3 to 120 characters.'),
      findsOneWidget,
    );
    expect(app.api.requests, isEmpty);

    await fill(tester, '  New freezer ', 'Shelf 3');
    await tapAndSettle(tester, find.text('Carlos Mendoza'));
    final loads = app.gateway.loads;
    await tapAndSettle(tester, save);

    expect(app.api.requests, [
      'POST /facilityassets/assets {"name":"New freezer",'
          '"category":"Cold Storage","facilityId":"fac-1",'
          '"storageUnit":"Local","location":"Shelf 3","status":"compliant",'
          '"responsible":"","responsibleUserId":"emp-1"}',
    ]);
    expect(app.gateway.loads, loads + 1);
    expect(find.text('Record saved'), findsOneWidget);
    expect(name, findsNothing);
  });

  testWidgets('others become responsible for what they register', (
    tester,
  ) async {
    final app = await ChangeApp.start(
      tester,
      role: 'pharmaOperationsCoordinator',
    );
    await openAssets(tester);
    await tapAndSettle(tester, add);
    expect(find.text('Responsible employee'), findsNothing);

    await fill(tester, 'New freezer');
    await tapAndSettle(tester, save);

    expect(
      app.api.requests.single,
      contains(
        '"responsible":"Ana María Rojas Torres",'
        '"responsibleUserId":"user-test"',
      ),
    );
  });

  testWidgets('opens an incident only with a long enough description', (
    tester,
  ) async {
    final app = await ChangeApp.start(tester, role: 'labTechnician');
    await openTab(tester, 'Alerts');
    await tapAndSettle(tester, add);

    await fill(tester, 'Spill', 'short');
    await tapAndSettle(tester, save);
    expect(
      find.text('The description must have 8 to 500 characters.'),
      findsOneWidget,
    );
    expect(app.api.requests, isEmpty);

    await fill(tester, 'Spill', 'Reagent spill');
    await tapAndSettle(tester, save);
    expect(
      app.api.requests.single,
      startsWith('POST /alertsincidents/incidents {"title":"Spill"'),
    );
  });

  testWidgets('needs equipment to add a sensor', (tester) async {
    final app = await ChangeApp.start(
      tester,
      extra: {'sensors.configure'},
      withEquipment: false,
    );
    await openTab(tester, 'Sensors');
    await tapAndSettle(tester, add);

    await fill(tester, 'Probe');
    await tapAndSettle(tester, save);

    expect(
      find.text('An authorized piece of equipment is needed to register this.'),
      findsOneWidget,
    );
    expect(app.api.requests, isEmpty);
  });

  testWidgets('keeps the form through updates and a lost connection', (
    tester,
  ) async {
    final app = await ChangeApp.start(tester);
    await openAssets(tester);
    await tapAndSettle(tester, add);
    await fill(tester, 'Half written', 'notes');

    await tester.pump(_tick);
    await tester.pumpAndSettle();
    expect(typed(tester, name), 'Half written');

    // Without connection the form is not offered, and comes back as it was.
    app.gateway.loadError = _offline;
    await tester.pump(_tick);
    await tester.pumpAndSettle();
    expect(add, findsNothing);
    app.gateway.loadError = null;
    await tester.pump(_tick);
    await tester.pumpAndSettle();

    expect(typed(tester, name), 'Half written');
    expect(typed(tester, note), 'notes');
  });

  testWidgets('keeps a rejected entry', (tester) async {
    final app = await ChangeApp.start(tester);
    await openAssets(tester);
    await tapAndSettle(tester, add);
    await fill(tester, 'New freezer');
    app.api.error = const ApiHttpException(
      status: 400,
      message: 'The facility does not exist.',
    );

    await tapAndSettle(tester, save);

    expect(find.text('The facility does not exist.'), findsOneWidget);
    expect(typed(tester, name), 'New freezer');
    expect(find.text('Record saved'), findsNothing);
    expect(app.api.requests, hasLength(1));
  });

  testWidgets('empties a saved form even if the list cannot be updated', (
    tester,
  ) async {
    final app = await ChangeApp.start(tester);
    await openAssets(tester);
    await tapAndSettle(tester, add);
    await fill(tester, 'New freezer');
    app.api.onSaved = () => app.gateway.loadError = _offline;

    await tapAndSettle(tester, save);

    expect(find.text('Saved; the list could not be updated.'), findsOneWidget);
    app.gateway.loadError = null;
    await tester.pump(_tick);
    await tester.pumpAndSettle();
    // Nothing is left to send twice.
    expect(name, findsNothing);
    await tapAndSettle(tester, add);
    expect(typed(tester, name), isEmpty);
    expect(app.api.requests, hasLength(1));
  });
}
