import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import '../support/app_robot.dart';
import '../support/change_app.dart';
import '../support/test_data.dart';
import '../support/test_users.dart';

const _offline = ApiNetworkException(NetworkProblem.connection);
const _tick = Duration(seconds: 15);
const _partial =
    'The configuration was saved, but the reading was not recorded.';

void main() {
  final save = find.byKey(const Key('saveEdit'));
  final dialog = find.byType(AlertDialog);

  /// Sensors with their limits.
  void giveLimits(ChangeApp app) => app.gateway.records = {
    ...app.gateway.records,
    RecordCollection.sensors: [
      record('1', {
        'name': 'Freezer probe',
        'code': 'SEN-1',
        'unit': '°C',
        'min': 2,
        'max': 8,
        'value': 4,
        'status': 'normal',
      }),
    ],
  };

  Future<ChangeApp> openSensorEditor(WidgetTester tester) async {
    final app = await ChangeApp.start(tester, extra: {'sensors.configure'});
    giveLimits(app);
    await openTab(tester, 'Sensors');
    await chooseAction(tester, 'Freezer probe', 'Configure / reading');
    return app;
  }

  const configured =
      'PATCH /sensormonitoring/sensors/1 {"name":"Freezer probe",'
      '"code":"SEN-1","unit":"°C","min":3.0,"max":8.0}';
  const measured = 'PATCH /sensormonitoring/sensors/1/reading {"value":9.5}';

  group('sensor limits', () {
    testWidgets('cannot be changed without the permission', (tester) async {
      await ChangeApp.start(tester);

      await openTab(tester, 'Sensors');

      expect(find.text('Actions'), findsNothing);
    });

    testWidgets('must make a range', (tester) async {
      final app = await openSensorEditor(tester);

      await tester.enterText(field('Minimum'), '12');
      await tapAndSettle(tester, save);
      expect(find.text('Invalid name or threshold range'), findsOneWidget);
      await tester.enterText(field('Minimum'), '2');
      await tester.enterText(field('Current reading'), 'Closed');
      await tapAndSettle(tester, save);
      expect(find.text('Reading must be numeric'), findsOneWidget);

      expect(app.api.requests, isEmpty);
    });

    testWidgets('are saved alone when the reading does not change', (
      tester,
    ) async {
      final app = await openSensorEditor(tester);

      await tester.enterText(field('Minimum'), '3');
      await tapAndSettle(tester, save);

      expect(app.api.requests, [configured]);
      expect(dialog, findsNothing);
    });

    testWidgets('are saved before a new reading', (tester) async {
      final app = await openSensorEditor(tester);

      await tester.enterText(field('Minimum'), '3');
      await tester.enterText(field('Current reading'), '9.5');
      await tapAndSettle(tester, save);

      expect(app.api.requests, [configured, measured]);
      expect(dialog, findsNothing);
    });

    testWidgets('stay open saying that only the reading failed', (
      tester,
    ) async {
      final app = await openSensorEditor(tester);
      app.api.onSaved = () => app.api.error = const ApiHttpException(
        status: 409,
        message: 'The sensor is blocked.',
      );

      await tester.enterText(field('Current reading'), '9.5');
      await tapAndSettle(tester, save);

      expect(find.text('$_partial The sensor is blocked.'), findsOneWidget);
      expect(typed(tester, field('Current reading')), '9.5');
      expect(app.api.requests, hasLength(2));
    });

    testWidgets('keep what was typed while the data changes', (tester) async {
      final app = await openSensorEditor(tester);
      await tester.enterText(field('Maximum'), '10');

      await tester.pump(_tick);
      await tester.pumpAndSettle();
      app.gateway.loadError = _offline;
      await tester.pump(_tick);
      await tester.pumpAndSettle();

      expect(typed(tester, field('Maximum')), '10');
      expect(
        find.text('No connection: changes cannot be saved.'),
        findsOneWidget,
      );
      expect(tester.widget<TextButton>(save).onPressed, isNull);
    });

    testWidgets('do not close while saving, and send once', (tester) async {
      final app = await openSensorEditor(tester);
      app.api.gate = Completer();
      await tester.enterText(field('Minimum'), '3');
      await tester.tap(save);
      await tester.pump(const Duration(seconds: 1));

      await tester.binding.handlePopRoute();
      await tester.tapAt(const Offset(4, 4));
      await tester.tap(save, warnIfMissed: false);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Saving...'), findsOneWidget);
      expect(app.api.requests, hasLength(1));

      app.api.gate!.complete();
      await tester.pumpAndSettle();
      expect(dialog, findsNothing);
    });

    testWidgets('close with the back button without sending', (tester) async {
      final app = await openSensorEditor(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(dialog, findsNothing);
      expect(find.text('Freezer probe'), findsOneWidget);
      expect(app.api.requests, isEmpty);
    });

    testWidgets('close if the permission is lost', (tester) async {
      final app = await openSensorEditor(tester);

      // The default permissions of the manager do not configure sensors.
      app.gateway.user = testUser();
      await tester.pump(_tick);
      await tester.pumpAndSettle();

      expect(dialog, findsNothing);
    });
  });

  group('equipment', () {
    testWidgets('is edited by the manager, who can unassign it', (
      tester,
    ) async {
      final app = await ChangeApp.start(tester);
      app.gateway.records = {
        ...app.gateway.records,
        RecordCollection.assets: [
          record('a1', {
            'name': 'Reagent Freezer',
            'category': 'Cold Storage',
            'facilityId': 'fac-1',
            'status': 'compliant',
          }),
        ],
      };
      await openAssets(tester);
      await chooseAction(tester, 'Reagent Freezer', 'Edit');

      await tester.enterText(field('Location'), 'Room 9');
      await tapAndSettle(tester, save);

      expect(app.api.requests, [
        'PATCH /facilityassets/assets/a1 {"name":"Reagent Freezer",'
            '"category":"Cold Storage","storageUnit":"","location":"Room 9",'
            '"facilityId":"fac-1","status":"compliant",'
            '"responsibleUserId":null}',
      ]);
    });

    testWidgets('is deleted only after confirming', (tester) async {
      final app = await ChangeApp.start(tester);
      await openAssets(tester);

      await chooseAction(tester, 'Reagent Freezer', 'Delete');
      await tapAndSettle(tester, find.text('Cancel'));
      expect(app.api.requests, isEmpty);

      await chooseAction(tester, 'Reagent Freezer', 'Delete');
      await tapAndSettle(tester, find.byKey(const Key('confirmDelete')));
      expect(app.api.requests, ['DELETE /facilityassets/assets/a1']);
      expect(dialog, findsNothing);
    });

    testWidgets('explains why it cannot be deleted', (tester) async {
      final app = await ChangeApp.start(tester);
      app.api.error = const ApiHttpException(
        status: 409,
        message: 'The asset has linked records.',
        code: 'ASSET_IN_USE',
      );
      await openAssets(tester);

      await chooseAction(tester, 'Reagent Freezer', 'Delete');
      await tapAndSettle(tester, find.byKey(const Key('confirmDelete')));

      expect(find.text('The asset has linked records.'), findsOneWidget);
      expect(find.text('Reagent Freezer'), findsOneWidget);
      expect(app.api.requests, hasLength(1));
    });
  });

  testWidgets('forms fit a narrow phone with text at 200 %', (tester) async {
    await ChangeApp.start(tester);
    tester.view.physicalSize = const Size(360, 4000);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openAssets(tester);
    await tapAndSettle(tester, find.byKey(const Key('addRecord')));
    await tapAndSettle(tester, find.byKey(const Key('saveEntry')));
    expect(tester.takeException(), isNull);

    await chooseAction(tester, 'Reagent Freezer', 'Edit');
    tester.view.physicalSize = const Size(360, 740);
    await tester.pumpAndSettle();

    expect(dialog, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('maintenance is updated', (tester) async {
    final app = await ChangeApp.start(tester);
    await openTab(tester, 'Equipment');
    await tapAndSettle(
      tester,
      find.widgetWithText(OutlinedButton, 'Maintenance history'),
    );
    await chooseAction(tester, 'm1', 'Edit maintenance');

    await tester.enterText(field('Notes'), 'Checked');
    await tapAndSettle(tester, save);

    expect(app.api.requests, [
      'PATCH /equipmentmaintenance/records/m1 {"status":"Completed",'
          '"notes":"Checked","responsible":""}',
    ]);
  });
}
