import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/app/app.dart';
import 'package:safelab_flutter_app/shared/application/preferences_store.dart';

import 'fake_api_client.dart';
import 'fake_identity_gateway.dart';
import 'fake_offline_cache.dart';
import 'fake_preferences_store.dart';
import 'fake_services.dart';

/// Starts the app as a new run, with what [preferences] has saved.
Future<void> launchApp(
  WidgetTester tester, {
  FakeIdentityGateway? gateway,
  PreferencesStore? preferences,
  FakeApiClient? api,
  FakeOfflineCache? cache,
}) async {
  // A very tall screen, so the screens of the app fit without scrolling.
  tester.view
    ..physicalSize = const Size(480, 2600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = preferences ?? FakePreferencesStore();
  final saved = await loadPreferencesOrDefault(store);
  await tester.pumpWidget(
    SafeLabApp(
      // A new key discards the state of a previous run.
      key: UniqueKey(),
      createServices: (_) =>
          fakeServices(gateway: gateway, api: api, cache: cache),
      preferencesStore: store,
      preferences: saved,
    ),
  );
  await tester.pumpAndSettle();
}

/// Fills the sign-in form with invented values and sends it.
Future<void> signIn(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('loginIdentifier')),
    'ana@example.test',
  );
  await tester.enterText(
    find.byKey(const Key('loginPassword')),
    'invented password',
  );
  await tester.tap(find.byKey(const Key('signInButton')));
  await tester.pumpAndSettle();
}

/// Taps a tab of the bottom navigation bar.
Future<void> openTab(WidgetTester tester, String label) => tapAndSettle(
  tester,
  find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Labels of the bottom navigation bar.
List<String> shownTabs(WidgetTester tester) => tester
    .widgetList<NavigationDestination>(find.byType(NavigationDestination))
    .map((destination) => destination.label)
    .toList();

/// Subtitle of the top bar, which names the open screen.
String shownTitle(WidgetTester tester) => tester
    .widget<Text>(
      find
          .descendant(of: find.byType(AppBar), matching: find.byType(Text))
          .at(1),
    )
    .data!;

Brightness shownBrightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(Scaffold).first)).brightness;
