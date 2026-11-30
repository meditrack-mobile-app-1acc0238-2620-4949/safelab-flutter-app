import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/app/app_state.dart';
import 'package:safelab_flutter_app/core/demo_store.dart';

const _manager = 'gerente.andes@safelab.test';

void main() {
  // The demo records are read from an asset.
  TestWidgetsFlutterBinding.ensureInitialized();
  late SafeLabState initial;

  setUpAll(() async => initial = SafeLabState(store: await DemoStore.load()));

  SafeLabState signedIn() => initial.signIn(_manager, 'any password')!;

  test('starts signed out, light and in English', () {
    expect(initial.signedIn, isFalse);
    expect(initial.darkMode, isFalse);
    expect(initial.t('Sensors', 'Sensores'), 'Sensors');
  });

  test('a change gives a new state and keeps the previous one', () {
    final changed = initial.withThemeToggled().withLanguageToggled();

    expect(changed.darkMode, isTrue);
    expect(changed.t('Sensors', 'Sensores'), 'Sensores');
    expect(initial.darkMode, isFalse);
    expect(initial.spanish, isFalse);
  });

  test('rejects a sign-in without password or with an unknown account', () {
    expect(initial.signIn(_manager, ''), isNull);
    expect(initial.signIn('nobody@safelab.test', 'any password'), isNull);
  });

  test('signing in and out keeps the preferences', () {
    final signedOut = initial
        .withThemeToggled()
        .signIn(_manager, 'any password')!
        .signOut();

    expect(signedOut.signedIn, isFalse);
    expect(signedOut.darkMode, isTrue);
  });

  test('the user cannot be modified in place', () {
    expect(
      () => signedIn().user!['firstName'] = 'Other',
      throwsUnsupportedError,
    );
  });

  test('a saved profile is trimmed and renames the user', () {
    final updated = signedIn().withProfile((
      firstName: '  ana ',
      lastName: ' rojas ',
      phone: ' 999888777 ',
    ))!;

    expect(updated.user, containsPair('firstName', 'ana'));
    expect(updated.user, containsPair('fullName', 'ana rojas'));
    expect(updated.user, containsPair('initials', 'AR'));
    expect(updated.user, containsPair('phone', '999888777'));
  });

  test('rejects a profile with a blank name or without a session', () {
    const blank = (firstName: ' ', lastName: 'Rojas', phone: '');
    const valid = (firstName: 'Ana', lastName: 'Rojas', phone: '');

    expect(signedIn().withProfile(blank), isNull);
    expect(initial.withProfile(valid), isNull);
  });
}
