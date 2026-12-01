import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/app/app_state.dart';

import '../support/test_data.dart';

void main() {
  const initial = SafeLabState();

  test('starts signed out, light and in English', () {
    expect(initial.user, isNull);
    expect(initial.darkMode, isFalse);
    expect(initial.t('Sensors', 'Sensores'), 'Sensors');
    expect(initial.languageTag, 'en-US');
  });

  test('a change gives a new state and keeps the previous one', () {
    final changed = initial.withThemeToggled().withLanguageToggled();

    expect(changed.darkMode, isTrue);
    expect(changed.t('Sensors', 'Sensores'), 'Sensores');
    expect(changed.languageTag, 'es-419');
    expect(initial.darkMode, isFalse);
    expect(initial.spanish, isFalse);
  });

  test('signing in and out keeps the preferences', () {
    final signedIn = initial.withThemeToggled().signedInWith(testWorkspace());

    expect(signedIn.user?.id, 'user-test');
    expect(signedIn.signedOut().user, isNull);
    expect(signedIn.signedOut().darkMode, isTrue);
  });
}
