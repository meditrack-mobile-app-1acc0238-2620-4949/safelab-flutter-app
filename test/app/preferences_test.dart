import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/preferences_store.dart';

import '../support/app_robot.dart';
import '../support/fake_preferences_store.dart';

void main() {
  testWidgets('starts light and in English when nothing is saved', (
    tester,
  ) async {
    await launchApp(tester);

    expect(shownBrightness(tester), Brightness.light);
    expect(find.text('Email or username'), findsOneWidget);
  });

  testWidgets('keeps the theme and language after a restart', (tester) async {
    final store = FakePreferencesStore();
    await launchApp(tester, preferences: store);

    await tester.tap(find.byTooltip('Switch to dark theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cambiar a español'));
    await tester.pumpAndSettle();
    await launchApp(tester, preferences: store);

    expect(shownBrightness(tester), Brightness.dark);
    expect(find.text('Correo o usuario'), findsOneWidget);
  });

  testWidgets('keeps the theme and language after signing out', (tester) async {
    final store = FakePreferencesStore(
      saved: const AppPreferences(darkMode: true, spanish: true),
    );
    await launchApp(tester, preferences: store);
    await signIn(tester);
    await openTab(tester, 'Más');

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Correo o usuario'), findsOneWidget);
    expect(shownBrightness(tester), Brightness.dark);
    expect(store.saved.darkMode, isTrue);
    expect(store.saved.spanish, isTrue);
  });

  testWidgets('keeps working when the storage fails', (tester) async {
    await launchApp(tester, preferences: FakePreferencesStore(failing: true));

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
