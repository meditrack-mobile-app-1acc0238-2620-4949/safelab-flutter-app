import 'dart:async';

import 'package:flutter/material.dart';

import '../identity_access/application/session_service.dart';
import '../identity_access/presentation/auth_flow.dart';
import '../shared/application/offline_data.dart';
import '../shared/application/preferences_store.dart';
import '../shared/domain/workspace.dart';
import 'app_localizations.dart';
import 'app_state.dart';
import 'app_theme.dart';
import 'safelab_shell.dart';
import 'services.dart';

/// Builds the services, giving them the language to ask the server for.
typedef CreateServices =
    SafeLabServices Function(String Function() languageTag);

class SafeLabApp extends StatefulWidget {
  const SafeLabApp({
    super.key,
    required this.createServices,
    required this.preferencesStore,
    this.preferences = const AppPreferences(),
  });
  final CreateServices createServices;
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
  late final SafeLabServices _services;
  late final OfflineData _offline;

  @override
  void initState() {
    super.initState();
    _state = SafeLabState(preferences: widget.preferences);
    _services = widget.createServices(() => _state.languageTag);
    _offline = OfflineData(
      _services.offlineCache,
      onError: (error) => debugPrint('The offline copy failed: $error'),
    );
    // A copy left by an earlier run belongs to a session that no longer exists.
    unawaited(_offline.forget());
  }

  SessionService get _session => _services.session;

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
    _show(workspace);
  }

  /// Shows data just received from the server and keeps a copy of it.
  void _show(Workspace workspace) {
    setState(() => _state = _state.signedInWith(workspace));
    unawaited(_offline.remember(workspace));
  }

  /// Leaves the signed-in screens and removes the copy on the device.
  void _leave([SessionExpired? reason]) {
    unawaited(_offline.forget());
    setState(() => _state = _state.signedOut(reason: reason));
  }

  /// Brings the latest data and permissions, or closes a session the server no
  /// longer accepts. Failures are thrown to the shell, which offers to retry.
  Future<void> _refresh() async {
    final SessionRefresh result;
    try {
      result = await _session.refresh();
    } on Exception catch (error) {
      if (isConnectionFailure(error)) await _showOfflineCopy();
      rethrow;
    }
    if (!mounted) return;
    switch (result) {
      case SessionRefreshed(:final workspace):
        _show(workspace);
      case SessionExpired():
        _leave(result);
      case SessionRefreshDiscarded():
        break;
    }
  }

  Future<void> _showOfflineCopy() async {
    final current = _state.workspace;
    if (current == null) return;
    final copy = await _offline.recall(current);
    // The session may have ended while the copy was being read.
    if (copy == null || !mounted || !identical(_state.workspace, current)) {
      return;
    }
    setState(() => _state = _state.signedInWith(copy));
  }

  /// Sends a change and returns whether the server saved it. Other failures are
  /// thrown to the shell, which explains them.
  Future<bool> _change(Future<void> Function() send) async {
    final outcome = await _session.perform(send);
    if (!mounted) return false;
    switch (outcome) {
      case ChangeSaved():
        return true;
      case ChangeEndedSession(:final expiry):
        _leave(expiry);
        return false;
      case ChangeDiscarded():
        return false;
    }
  }

  /// Leaves the app at once; the token is revoked in the background.
  void _signOut() {
    unawaited(_session.signOut());
    _leave();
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
          ? AuthFlow(
              state: _state,
              onSignIn: _signIn,
              registration: _services.registration,
              initialFailure: _state.sessionEnd,
              onToggleTheme: _toggleTheme,
              onToggleLanguage: _toggleLanguage,
            )
          : SafeLabShell(
              state: _state,
              workspace: workspace,
              services: _services,
              onRefresh: _refresh,
              onChange: _change,
              onToggleTheme: _toggleTheme,
              onToggleLanguage: _toggleLanguage,
              onSignOut: _signOut,
            ),
    );
  }
}
