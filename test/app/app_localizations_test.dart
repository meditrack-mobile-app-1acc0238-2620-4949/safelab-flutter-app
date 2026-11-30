import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/app/app.dart';
import 'package:safelab_flutter_app/core/demo_store.dart';
import 'package:safelab_flutter_app/shared/application/preferences_store.dart';

import '../support/fake_preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DemoStore demoStore;

  setUpAll(() async => demoStore = await DemoStore.load());

  Future<void> pumpApp(
    WidgetTester tester, {
    AppPreferences preferences = const AppPreferences(),
  }) async {
    await tester.pumpWidget(
      SafeLabApp(
        store: demoStore,
        preferencesStore: FakePreferencesStore(saved: preferences),
        preferences: preferences,
      ),
    );
    await tester.pumpAndSettle();
  }

  BuildContext screen(WidgetTester tester) =>
      tester.element(find.byType(Scaffold).first);

  testWidgets('uses en_US and the light theme by default', (tester) async {
    await pumpApp(tester);

    final context = screen(tester);
    expect(Localizations.localeOf(context), const Locale('en', 'US'));
    expect(MaterialLocalizations.of(context).backButtonTooltip, 'Back');
    expect(Theme.of(context).brightness, Brightness.light);
    expect(find.byTooltip('Switch to dark theme'), findsOneWidget);
  });

  testWidgets('switches the app and framework texts to es_419', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Cambiar a español'));
    await tester.pumpAndSettle();

    final context = screen(tester);
    expect(Localizations.localeOf(context), const Locale('es', '419'));
    expect(MaterialLocalizations.of(context).backButtonTooltip, 'Atrás');
    expect(WidgetsLocalizations.of(context).copyButtonLabel, 'Copiar');
    expect(CupertinoLocalizations.of(context).pasteButtonLabel, 'Pegar');
    expect(find.text('Ingresar'), findsOneWidget);
    expect(find.byTooltip('Activar modo oscuro'), findsOneWidget);
    expect(find.byTooltip('Switch to English'), findsOneWidget);
    expect(find.byTooltip('Mostrar contraseña'), findsOneWidget);
  });

  testWidgets('formats dates in the active language', (tester) async {
    await pumpApp(tester);
    final month = DateTime(2026, 11);

    expect(
      MaterialLocalizations.of(screen(tester)).formatMonthYear(month),
      'November 2026',
    );

    await tester.tap(find.byTooltip('Cambiar a español'));
    await tester.pumpAndSettle();

    final spanish = MaterialLocalizations.of(screen(tester));
    expect(spanish.formatMonthYear(month), 'noviembre de 2026');
    expect(spanish.datePickerHelpText, 'Selecciona una fecha');
  });

  testWidgets('shows the text selection menu in Spanish', (tester) async {
    await pumpApp(tester, preferences: const AppPreferences(spanish: true));
    final field = find.byKey(const Key('loginIdentifier'));
    await tester.enterText(field, 'gerente');
    await tester.pumpAndSettle();

    final text = find.descendant(
      of: field,
      matching: find.byType(EditableText),
    );
    await tester.longPressAt(
      tester.getRect(text).centerLeft + const Offset(10, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Copiar'), findsOneWidget);
    expect(find.text('Cortar'), findsOneWidget);
  });

  testWidgets('starts with the stored theme', (tester) async {
    await pumpApp(tester, preferences: const AppPreferences(darkMode: true));

    expect(Theme.of(screen(tester)).brightness, Brightness.dark);
    expect(find.byTooltip('Switch to light theme'), findsOneWidget);
  });
}
