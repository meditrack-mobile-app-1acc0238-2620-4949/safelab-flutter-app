import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/core/demo_store.dart';

import '../../support/app_robot.dart';
import '../../support/fake_preferences_store.dart';

const _savedMessage = 'Saved in memory (demo)';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DemoStore demoStore;

  setUpAll(() async => demoStore = await DemoStore.load());

  Future<void> openEditDialog(WidgetTester tester) async {
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
  }

  Future<void> openProfile(WidgetTester tester) async {
    await launchApp(tester, demoStore, FakePreferencesStore());
    await signInAsManager(tester);
    await tester.tap(find.byTooltip('Open my profile'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String key, String text) =>
      tester.enterText(find.byKey(Key(key)), text);

  Future<void> close(WidgetTester tester, String button) async {
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  testWidgets('saving updates the screen and the toolbar', (tester) async {
    await openProfile(tester);
    await openEditDialog(tester);

    await type(tester, 'profileFirstName', 'Ana');
    await type(tester, 'profileLastName', 'Rojas');
    await close(tester, 'Save');

    expect(find.text('Ana Rojas'), findsOneWidget);
    expect(find.text('AR'), findsWidgets);
    expect(find.text(_savedMessage), findsOneWidget);
    // The dialog released its controllers without breaking its exit animation.
    expect(tester.takeException(), isNull);

    await openEditDialog(tester);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('profileFirstName')))
          .controller!
          .text,
      'Ana',
    );
  });

  testWidgets('cancelling changes nothing', (tester) async {
    await openProfile(tester);
    await openEditDialog(tester);

    await type(tester, 'profileFirstName', 'Ana');
    await close(tester, 'Cancel');

    expect(find.text('Ana'), findsNothing);
    expect(find.text(_savedMessage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a blank name is not saved', (tester) async {
    await openProfile(tester);
    await openEditDialog(tester);

    await type(tester, 'profileFirstName', '   ');
    await close(tester, 'Save');

    expect(find.text(_savedMessage), findsNothing);
  });
}
