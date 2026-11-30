import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/core/demo_store.dart';
import 'package:safelab_flutter_app/shared/application/preferences_store.dart';

import '../support/app_robot.dart';
import '../support/fake_preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DemoStore demoStore;

  setUpAll(() async => demoStore = await DemoStore.load());

  testWidgets('starts light and in English when nothing is saved', (
    tester,
  ) async {
    await launchApp(tester, demoStore, FakePreferencesStore());

    expect(shownBrightness(tester), Brightness.light);
    expect(find.text('Email or username'), findsOneWidget);
  });

  testWidgets('keeps the theme and language after a restart', (tester) async {
    final store = FakePreferencesStore();
    await launchApp(tester, demoStore, store);

    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cambiar a español'));
    await tester.pumpAndSettle();
    await launchApp(tester, demoStore, store);

    expect(shownBrightness(tester), Brightness.dark);
    expect(find.text('Correo o usuario'), findsOneWidget);
  });

  testWidgets('keeps the theme and language after signing out', (tester) async {
    final store = FakePreferencesStore(
      saved: const AppPreferences(darkMode: true, spanish: true),
    );
    await launchApp(tester, demoStore, store);
    await signInAsManager(tester);
    await openTab(tester, 'Más');

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Correo o usuario'), findsOneWidget);
    expect(shownBrightness(tester), Brightness.dark);
    expect(store.saved.darkMode, isTrue);
    expect(store.saved.spanish, isTrue);
  });

  testWidgets('keeps working when the storage fails', (tester) async {
    await launchApp(tester, demoStore, FakePreferencesStore(failing: true));

    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pumpAndSettle();

    expect(shownBrightness(tester), Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  test('reports a storage failure instead of throwing', () async {
    Object? reported;

    await savePreferencesSafely(
      FakePreferencesStore(failing: true),
      const AppPreferences(darkMode: true),
      onError: (error) => reported = error,
    );

    expect(reported, isStateError);
  });
}
