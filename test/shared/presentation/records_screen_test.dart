import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import '../../support/app_robot.dart';
import '../../support/fake_identity_gateway.dart';
import '../../support/test_data.dart';
import '../../support/test_users.dart';

const _search = Key('recordSearch');

Finder _inDialog(String text) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

void main() {
  Future<void> openSensors(WidgetTester tester) async {
    await launchApp(tester);
    await signIn(tester);
    await openTab(tester, 'Sensors');
  }

  testWidgets('lists the records with their status', (tester) async {
    await openSensors(tester);

    expect(find.text('3 records'), findsOneWidget);
    expect(find.text('SEN-1 · 3.8 °C'), findsOneWidget);
    expect(find.text('SEN-3 · Closed °C'), findsOneWidget);
    expect(find.text('Out-of-range'), findsOneWidget);
  });

  testWidgets('searches and says when nothing matches', (tester) async {
    await openSensors(tester);

    await tester.enterText(find.byKey(_search), 'freezer');
    await tester.pumpAndSettle();
    expect(find.text('1 records'), findsOneWidget);
    expect(find.text('Freezer probe'), findsOneWidget);
    expect(find.text('Room humidity'), findsNothing);

    await tester.enterText(find.byKey(_search), 'zzzxyz');
    await tester.pumpAndSettle();
    expect(find.text('0 records'), findsOneWidget);
    expect(find.text('No matching records'), findsOneWidget);
  });

  testWidgets('filters by status, together with the search', (tester) async {
    await openSensors(tester);

    await tapAndSettle(tester, find.byKey(const Key('statusFilter')));
    await tapAndSettle(
      tester,
      find.widgetWithText(PopupMenuItem<String>, 'Disconnected'),
    );

    expect(find.text('Status: Disconnected'), findsOneWidget);
    expect(find.text('1 records'), findsOneWidget);
    expect(find.text('Storage door'), findsOneWidget);

    await tester.enterText(find.byKey(_search), 'freezer');
    await tester.pumpAndSettle();
    expect(find.text('No matching records'), findsOneWidget);

    await tapAndSettle(tester, find.byKey(const Key('statusFilter')));
    await tapAndSettle(
      tester,
      find.widgetWithText(PopupMenuItem<String>, 'All'),
    );
    expect(find.text('Freezer probe'), findsOneWidget);
  });

  testWidgets('back closes the status menu before leaving', (tester) async {
    await openSensors(tester);
    await tapAndSettle(tester, find.byKey(const Key('statusFilter')));
    expect(find.byType(PopupMenuItem<String>), findsWidgets);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(PopupMenuItem<String>), findsNothing);
    expect(shownTitle(tester), 'Sensors');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(shownTitle(tester), 'Home');
  });

  testWidgets('changing the tab closes the status menu', (tester) async {
    await openSensors(tester);
    await tapAndSettle(tester, find.byKey(const Key('statusFilter')));

    await openTab(tester, 'Alerts');

    expect(find.byType(PopupMenuItem<String>), findsNothing);
    expect(shownTitle(tester), 'Alerts');
  });

  testWidgets('without Home, back closes the menu before leaving', (
    tester,
  ) async {
    final gateway = FakeIdentityGateway(
      user: testUser(permissions: {'sensors.view'}),
    );
    await launchApp(tester, gateway: gateway);
    await signIn(tester);
    await openTab(tester, 'Sensors');
    final scope = find.byWidgetPredicate((widget) => widget is PopScope);
    bool leaves() => (tester.widget(scope) as PopScope).canPop;
    expect(leaves(), isTrue);

    await tapAndSettle(tester, find.byKey(const Key('statusFilter')));
    expect(leaves(), isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(PopupMenuItem<String>), findsNothing);
    expect(shownTitle(tester), 'Sensors');
    expect(leaves(), isTrue);
  });

  testWidgets('shows the fields of a record in a dialog', (tester) async {
    await openSensors(tester);

    await tapAndSettle(tester, find.text('Freezer probe'));

    for (final text in ['ID', 'Code', 'SEN-1', 'value', '3.8', 'Normal']) {
      expect(_inDialog(text), findsOneWidget, reason: text);
    }
    await tapAndSettle(tester, find.text('Close'));
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('back and a tap outside close the dialog only', (tester) async {
    await openSensors(tester);

    await tapAndSettle(tester, find.text('Freezer probe'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(shownTitle(tester), 'Sensors');

    await tapAndSettle(tester, find.text('Freezer probe'));
    // The barrier covers the bottom bar too.
    await tester.tapAt(const Offset(5, 2590));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(shownTitle(tester), 'Sensors');
  });

  testWidgets('changes list and starts its search over', (tester) async {
    await launchApp(tester);
    await signIn(tester);
    await openTab(tester, 'Equipment');
    await tester.enterText(find.byKey(_search), 'rack');
    await tester.pumpAndSettle();
    expect(find.text('Sample Rack'), findsOneWidget);
    expect(find.text('Reagent Freezer'), findsNothing);

    await tapAndSettle(
      tester,
      find.widgetWithText(OutlinedButton, 'Maintenance history'),
    );

    expect(find.text('1 records'), findsOneWidget);
    expect(find.text('Calibration · 2026-11-20'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(_search)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('a section of More lists its records', (tester) async {
    await launchApp(tester);
    await signIn(tester);
    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text('Facilities & assets'));

    expect(find.text('0 records'), findsOneWidget);
    await tapAndSettle(tester, find.widgetWithText(OutlinedButton, 'Assets'));
    expect(find.text('Reagent Freezer'), findsOneWidget);
  });

  testWidgets('fits a narrow phone with text at 200 %', (tester) async {
    final gateway = FakeIdentityGateway();
    await launchApp(tester, gateway: gateway);
    tester.view.physicalSize = const Size(360, 4000);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await signIn(tester);
    await openTab(tester, 'Equipment');
    await tapAndSettle(tester, find.byTooltip('Cambiar a español'));

    // The failure banner, and then a dialog on a screen of common height.
    gateway.loadError = const ApiNetworkException(NetworkProblem.connection);
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('syncRetry')), findsOneWidget);
    await tapAndSettle(tester, find.text('Reagent Freezer'));
    tester.view.physicalSize = const Size(360, 740);
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('is written in Spanish', (tester) async {
    await openSensors(tester);

    await tapAndSettle(tester, find.byTooltip('Cambiar a español'));

    expect(find.text('3 registros'), findsOneWidget);
    expect(find.text('Buscar registros'), findsOneWidget);
    expect(find.text('Estado: Todos'), findsOneWidget);
    expect(find.text('Fuera de rango'), findsOneWidget);
  });

  group('Export CSV', () {
    const export = Key('exportCsv');

    /// Replaces the clipboard of the device and returns what is copied to it.
    List<String> fakeClipboard(WidgetTester tester, {bool fails = false}) {
      final copied = <String>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method != 'Clipboard.setData') return null;
        if (fails) throw PlatformException(code: 'too-large');
        copied.add((call.arguments as Map)['text'] as String);
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      return copied;
    }

    const header = '"id","code","name","unit","value","status","connection"';

    testWidgets('copies the records that match and says so', (tester) async {
      final copied = fakeClipboard(tester);
      await openSensors(tester);
      await tester.enterText(find.byKey(_search), 'freezer');
      await tester.pumpAndSettle();

      await tapAndSettle(tester, find.byKey(export));

      expect(copied, [
        '$header\n"1","SEN-1","Freezer probe","°C","3.8","normal","online"',
      ]);
      expect(
        find.text('CSV copied to the clipboard. Records: 1'),
        findsOneWidget,
      );
    });

    testWidgets('follows the status filter', (tester) async {
      final copied = fakeClipboard(tester);
      await openSensors(tester);
      await tapAndSettle(tester, find.byKey(const Key('statusFilter')));
      await tapAndSettle(
        tester,
        find.widgetWithText(PopupMenuItem<String>, 'Disconnected'),
      );

      await tapAndSettle(tester, find.byKey(export));

      expect(copied.single.split('\n'), hasLength(2));
      expect(copied.single, contains('Storage door'));
    });

    testWidgets('exports only what the latest data allows', (tester) async {
      final copied = fakeClipboard(tester);
      final gateway = FakeIdentityGateway();
      await launchApp(tester, gateway: gateway);
      await signIn(tester);
      await openTab(tester, 'Sensors');
      gateway.records = {
        RecordCollection.sensors: [sensor('9', 'Only probe')],
      };
      await tester.pump(const Duration(seconds: 15));
      await tester.pumpAndSettle();

      await tapAndSettle(tester, find.byKey(export));

      expect(copied.single, contains('Only probe'));
      expect(copied.single, isNot(contains('Freezer probe')));
    });

    testWidgets('exports the list that is shown, in Spanish too', (
      tester,
    ) async {
      final copied = fakeClipboard(tester);
      await launchApp(tester);
      await signIn(tester);
      await openTab(tester, 'Equipment');
      await tapAndSettle(tester, find.byTooltip('Cambiar a español'));
      await tapAndSettle(
        tester,
        find.widgetWithText(OutlinedButton, 'Historial de mantenimiento'),
      );

      await tapAndSettle(tester, find.text('Exportar CSV'));

      expect(copied.single, contains('"Calibration"'));
      expect(copied.single, isNot(contains('Reagent Freezer')));
      expect(
        find.text('CSV copiado al portapapeles. Registros: 1'),
        findsOneWidget,
      );
    });

    testWidgets('says when the clipboard rejects it', (tester) async {
      fakeClipboard(tester, fails: true);
      await openSensors(tester);

      await tapAndSettle(tester, find.byKey(export));

      expect(find.text('The CSV could not be copied.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('is not offered on the dashboard', (tester) async {
      await launchApp(tester);
      await signIn(tester);

      expect(find.byKey(export), findsNothing);
    });
  });
}
