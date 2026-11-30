import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/core/demo_store.dart';

import '../support/app_robot.dart';
import '../support/fake_preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DemoStore demoStore;

  setUpAll(() async => demoStore = await DemoStore.load());

  testWidgets('stays on the sign-in screen when it is rejected', (
    tester,
  ) async {
    await launchApp(tester, demoStore, FakePreferencesStore());

    await signInAsManager(tester, password: '');

    expect(
      find.text('Select a demo account and enter a nonempty password.'),
      findsOneWidget,
    );
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('a shared change keeps the open page', (tester) async {
    await launchApp(tester, demoStore, FakePreferencesStore());
    await signInAsManager(tester);
    await openTab(tester, 'Sensors');

    await tester.tap(find.byTooltip('Cambiar a español'));
    await tester.pumpAndSettle();

    expect(find.text('Últimas lecturas y estado de dispositivos.'), findsOne);
  });
}
