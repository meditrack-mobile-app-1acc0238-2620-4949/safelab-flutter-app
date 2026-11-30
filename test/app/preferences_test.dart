import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/app/app_state.dart';
import 'package:safelab_flutter_app/core/demo_store.dart';
import 'package:safelab_flutter_app/shared/application/preferences_store.dart';

import '../support/fake_preferences_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DemoStore demoStore;

  setUpAll(() async => demoStore = await DemoStore.load());

  Future<SafeLabState> start(PreferencesStore store) async => SafeLabState(
    demoStore,
    preferencesStore: store,
    preferences: await loadPreferencesOrDefault(store),
  );

  test('starts light and in English when nothing is saved', () async {
    final state = await start(FakePreferencesStore());

    expect(state.darkMode, isFalse);
    expect(state.spanish, isFalse);
  });

  test('keeps the theme and language after a restart', () async {
    final store = FakePreferencesStore();
    final state = await start(store);

    await state.toggleTheme();
    await state.toggleLanguage();
    final restarted = await start(store);

    expect(restarted.darkMode, isTrue);
    expect(restarted.spanish, isTrue);
  });

  test('keeps the theme and language after signing out', () async {
    final store = FakePreferencesStore(
      saved: const AppPreferences(darkMode: true, spanish: true),
    );
    final state = await start(store);
    state.signIn('gerente.andes@safelab.test', 'any password');

    state.signOut();

    expect(state.darkMode, isTrue);
    expect(state.spanish, isTrue);
    expect(store.saved.darkMode, isTrue);
  });

  test('keeps working when the storage fails', () async {
    final state = await start(FakePreferencesStore(failing: true));
    var notifications = 0;
    state.addListener(() => notifications++);

    await state.toggleTheme();

    expect(state.darkMode, isTrue);
    expect(notifications, 1);
  });
}
