import 'dart:async';

import 'package:flutter/material.dart';

import '../identity_access/application/session_service.dart';
import '../identity_access/presentation/login_screen.dart';
import '../shared/application/preferences_store.dart';
import 'app_localizations.dart';
import 'app_state.dart';
import 'app_theme.dart';
import 'safelab_shell.dart';

/// Builds the session, giving it the language to ask the server for.
typedef CreateSession = SessionService Function(String Function() languageTag);

class SafeLabApp extends StatefulWidget {
  const SafeLabApp({
    super.key,
    required this.createSession,
    required this.preferencesStore,
    this.preferences = const AppPreferences(),
  });
  final CreateSession createSession;
  final PreferencesStore preferencesStore;

  /// Preferences stored on a previous run.
  final AppPreferences preferences;

  @override
  State<SafeLabApp> createState() => _SafeLabAppState();
}

/// Owns the shared state. Screens receive it through their constructors and ask
/// for changes through callbacks; `setState` then rebuilds the app.
class _SafeLabAppState extends State<SafeLabApp> {
  late SafeLabState _state;
  late final SessionService _session;

  @override
  void initState() {
    super.initState();
    _state = SafeLabState(preferences: widget.preferences);
    _session = widget.createSession(() => _state.languageTag);
  }

  void _toggleTheme() => _changePreferences(_state.withThemeToggled());

  void _toggleLanguage() => _changePreferences(_state.withLanguageToggled());

  /// Applies the change at once and then stores it.
  Future<void> _changePreferences(SafeLabState next) async {
    setState(() => _state = next);
    await savePreferencesSafely(
      widget.preferencesStore,
      next.preferences,
      onError: (error) => debugPrint('Preferences were not saved: $error'),
    );
  }

  /// Failures are thrown to the sign-in screen, which explains them.
  Future<void> _signIn(String identifier, String password) async {
    final workspace = await _session.signIn(identifier, password);
    if (workspace == null || !mounted) return;
    setState(() => _state = _state.signedInWith(workspace));
  }

  /// Brings the latest data and permissions, or closes a session the server no
  /// longer accepts. Failures are thrown to the shell, which offers to retry.
  Future<void> _refresh() async {
    final result = await _session.refresh();
    if (!mounted) return;
    switch (result) {
      case SessionRefreshed(:final workspace):
        setState(() => _state = _state.signedInWith(workspace));
      case SessionExpired():
        setState(() => _state = _state.signedOut(reason: result));
      case SessionRefreshDiscarded():
        break;
    }
  }

  /// Leaves the app at once; the token is revoked in the background.
  void _signOut() {
    unawaited(_session.signOut());
    setState(() => _state = _state.signedOut());
  }

  @override
  Widget build(BuildContext context) {
    final workspace = _state.workspace;
    return MaterialApp(
      title: 'SafeLab',
      debugShowCheckedModeBanner: false,
      theme: safeLabTheme(_state.darkMode),
      // Chosen in the app, not taken from the device: English by default.
      locale: _state.spanish ? spanishLocale : englishLocale,
      supportedLocales: appLocales,
      localizationsDelegates: appLocalizationsDelegates,
      // Keep a phone-sized canvas when presenting the app in a desktop browser.
      // On Android phones the layout remains full-width.
      builder: (context, child) {
        if (MediaQuery.sizeOf(context).width < 600) {
          return child ?? const SizedBox.shrink();
        }
        return ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ClipRect(child: child ?? const SizedBox.shrink()),
            ),
          ),
        );
      },
      home: workspace == null
          ? LoginScreen(
              state: _state,
              onSignIn: _signIn,
              initialFailure: _state.sessionEnd,
              onToggleTheme: _toggleTheme,
              onToggleLanguage: _toggleLanguage,
            )
          : SafeLabShell(
              state: _state,
              workspace: workspace,
              onRefresh: _refresh,
              onToggleTheme: _toggleTheme,
              onToggleLanguage: _toggleLanguage,
              onSignOut: _signOut,
            ),
    );
  }
}
