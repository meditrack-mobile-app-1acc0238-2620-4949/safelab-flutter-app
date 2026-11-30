import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/app/app.dart';
import 'package:safelab_flutter_app/core/demo_store.dart';
import 'package:safelab_flutter_app/shared/application/preferences_store.dart';

/// Starts the app as a new run, with what [preferencesStore] has saved.
Future<void> launchApp(
  WidgetTester tester,
  DemoStore demoStore,
  PreferencesStore preferencesStore,
) async {
  // A tall phone screen, so the short screens of the app fit without scrolling.
  tester.view
    ..physicalSize = const Size(480, 1400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final preferences = await loadPreferencesOrDefault(preferencesStore);
  await tester.pumpWidget(
    SafeLabApp(
      // A new key discards the state of a previous run.
      key: UniqueKey(),
      store: demoStore,
      preferencesStore: preferencesStore,
      preferences: preferences,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> signInAsManager(
  WidgetTester tester, {
  String password = 'any password',
}) async {
  await tester.enterText(
    find.byKey(const Key('loginIdentifier')),
    'gerente.andes@safelab.test',
  );
  await tester.enterText(find.byKey(const Key('loginPassword')), password);
  await tester.tap(find.byKey(const Key('signInButton')));
  await tester.pumpAndSettle();
}

/// Taps a tab of the bottom navigation bar.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

Brightness shownBrightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first)).brightness;
