import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/widgets/safelab_widgets.dart';

import '../support/app_robot.dart';
import '../support/fake_identity_gateway.dart';
import '../support/test_users.dart';

void main() {
  Map<String, String> metrics(WidgetTester tester) => {
    for (final card in tester.widgetList<MetricCard>(find.byType(MetricCard)))
      card.title: card.value,
  };

  testWidgets('counts like Android', (tester) async {
    await launchApp(tester);
    await signIn(tester);

    expect(metrics(tester), {
      'Sensors': '3',
      'Online': '2',
      'Equipment': '2',
      'Alerts': '3',
      'Incidents': '2',
    });
  });

  testWidgets('shows the first four alerts and counts them all', (
    tester,
  ) async {
    await launchApp(tester);
    await signIn(tester);

    expect(find.text('5 records'), findsOneWidget);
    for (final id in ['A', 'B', 'C', 'D']) {
      expect(find.text('Alert $id'), findsOneWidget);
    }
    expect(find.text('Alert E'), findsNothing);

    await tapAndSettle(tester, find.text('Alert A'));
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Invented message A'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('its shortcuts open the tabs', (tester) async {
    await launchApp(tester);
    await signIn(tester);

    await tapAndSettle(tester, find.text('View all'));
    expect(shownTitle(tester), 'Alerts');

    await openTab(tester, 'Home');
    await tapAndSettle(tester, find.text('Readings and connected devices'));
    expect(shownTitle(tester), 'Sensors');
  });

  testWidgets('offers no shortcut without permission', (tester) async {
    final gateway = FakeIdentityGateway(
      user: testUser(permissions: {'dashboard.view', 'sensors.view'}),
      records: {},
    );
    await launchApp(tester, gateway: gateway);
    await signIn(tester);

    expect(find.text('Readings and connected devices'), findsOneWidget);
    expect(find.text('Alerts & incidents'), findsNothing);
    expect(find.text('Recent alerts'), findsNothing);
    expect(metrics(tester)['Alerts'], '0');
  });

  testWidgets('fits a narrow phone with text at 200 %', (tester) async {
    await launchApp(tester);
    tester.view.physicalSize = const Size(360, 5000);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await signIn(tester);

    expect(find.text('Alert A'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
