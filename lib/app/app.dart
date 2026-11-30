import 'package:flutter/material.dart';

import '../core/demo_store.dart';
import '../features/auth/login_screen.dart';
import '../features/home/overview_screens.dart';
import '../features/operations/operations_screens.dart';
import '../features/organizations/organizations_screens.dart';
import '../features/profile/profile_screen.dart';
import '../features/users/users_screens.dart';
import '../shared/application/preferences_store.dart';
import '../shared/widgets/safelab_widgets.dart';
import 'app_localizations.dart';
import 'app_state.dart';
import 'app_theme.dart';
import 'appearance_controls.dart';

class SafeLabApp extends StatefulWidget {
  const SafeLabApp({
    super.key,
    required this.store,
    required this.preferencesStore,
    this.preferences = const AppPreferences(),
  });
  final DemoStore store;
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

  @override
  void initState() {
    super.initState();
    _state = SafeLabState(store: widget.store, preferences: widget.preferences);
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

  bool _signIn(String identifier, String password) =>
      _apply(_state.signIn(identifier, password));

  void _signOut() => _apply(_state.signOut());

  bool _saveProfile(ProfileDraft draft) => _apply(_state.withProfile(draft));

  /// Shows [next], unless the operation was rejected.
  bool _apply(SafeLabState? next) {
    if (next == null) return false;
    setState(() => _state = next);
    return true;
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SafeLab Flutter',
    debugShowCheckedModeBanner: false,
    theme: safeLabTheme(_state.darkMode),
    // Chosen in the app, not taken from the device: English by default.
    locale: _state.spanish ? spanishLocale : englishLocale,
    supportedLocales: appLocales,
    localizationsDelegates: appLocalizationsDelegates,
    // Keep a phone-sized canvas when presenting the mobile prototype in a
    // desktop browser. On Android phones the layout remains full-width.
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
    home: _state.signedIn
        ? SafeLabShell(
            state: _state,
            onToggleTheme: _toggleTheme,
            onToggleLanguage: _toggleLanguage,
            onSaveProfile: _saveProfile,
            onSignOut: _signOut,
          )
        : LoginScreen(
            state: _state,
            onSignIn: _signIn,
            onToggleTheme: _toggleTheme,
            onToggleLanguage: _toggleLanguage,
          ),
  );
}

class SafeLabShell extends StatefulWidget {
  const SafeLabShell({
    super.key,
    required this.state,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    required this.onSaveProfile,
    required this.onSignOut,
  });
  final SafeLabState state;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;
  final bool Function(ProfileDraft draft) onSaveProfile;
  final VoidCallback onSignOut;

  @override
  State<SafeLabShell> createState() => _SafeLabShellState();
}

class _SafeLabShellState extends State<SafeLabShell> {
  String page = 'overview';
  String? recordId;
  final List<(String, String?)> history = [];

  void navigate(String destination, {String? id}) {
    if (destination == page && id == recordId) return;
    setState(() {
      history.add((page, recordId));
      page = destination;
      recordId = id;
    });
  }

  void goBack() {
    if (history.isEmpty) {
      selectPage('overview');
      return;
    }
    setState(() {
      final previous = history.removeLast();
      page = previous.$1;
      recordId = previous.$2;
    });
  }

  void selectPage(String destination) {
    setState(() {
      history.clear();
      page = destination;
      recordId = null;
    });
  }

  String get sectionTitle => switch (page) {
    'overview' =>
      widget.state.isPlatform
          ? widget.state.t('Overview', 'Resumen')
          : widget.state.t('Home', 'Inicio'),
    'organizations' ||
    'organizationDetail' => widget.state.t('Organizations', 'Organizaciones'),
    'users' || 'userDetail' => widget.state.t(
      'Users & permissions',
      'Usuarios y permisos',
    ),
    'sensors' => widget.state.t('Sensors', 'Sensores'),
    'alerts' => widget.state.t('Alerts & incidents', 'Alertas e incidentes'),
    'equipment' => widget.state.t('Equipment', 'Equipos'),
    'activity' => widget.state.t('Activity & audit', 'Actividad y auditoría'),
    'subscriptions' => widget.state.t('Subscriptions', 'Suscripciones'),
    'profile' => widget.state.t('My profile', 'Mi perfil'),
    'more' => widget.state.t('More', 'Más'),
    _ => widget.state.t('All records', 'Todos los registros'),
  };

  Widget get body {
    final state = widget.state;
    return switch (page) {
      'overview' => OverviewScreen(state: state, onNavigate: navigate),
      'organizations' => OrganizationsScreen(
        state: state,
        onNavigate: navigate,
      ),
      'organizationDetail' => OrganizationDetailScreen(
        state: state,
        organizationId: recordId,
        onNavigate: navigate,
      ),
      'users' => UsersScreen(state: state, onNavigate: navigate),
      'userDetail' => UserDetailScreen(state: state, userId: recordId),
      'profile' => ProfileScreen(state: state, onSave: widget.onSaveProfile),
      'more' => MoreScreen(
        state: state,
        onNavigate: navigate,
        onSignOut: widget.onSignOut,
      ),
      'sensors' || 'alerts' || 'equipment' || 'activity' || 'subscriptions' =>
        OperationsScreen(state: state, kind: page, onNavigate: navigate),
      _ when page.startsWith('recordDetail:') => OperationDetailScreen(
        state: state,
        kind: page.substring('recordDetail:'.length),
        recordId: recordId,
      ),
      _ => OverviewScreen(state: state, onNavigate: navigate),
    };
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final isPlatform = state.isPlatform;
    final destinations = isPlatform
        ? <(String, String, IconData)>[
            (
              'overview',
              state.t('Overview', 'Resumen'),
              Icons.grid_view_rounded,
            ),
            (
              'organizations',
              state.t('Organizations', 'Empresas'),
              Icons.business_outlined,
            ),
            (
              'activity',
              state.t('Activity', 'Actividad'),
              Icons.history_rounded,
            ),
            ('more', state.t('More', 'Más'), Icons.apps_rounded),
          ]
        : <(String, String, IconData)>[
            ('overview', state.t('Home', 'Inicio'), Icons.home_rounded),
            ('sensors', state.t('Sensors', 'Sensores'), Icons.sensors_rounded),
            (
              'alerts',
              state.t('Alerts', 'Alertas'),
              Icons.notifications_outlined,
            ),
            (
              'equipment',
              state.t('Equipment', 'Equipos'),
              Icons.settings_outlined,
            ),
            ('more', state.t('More', 'Más'), Icons.apps_rounded),
          ];
    final active = destinations.indexWhere((e) => e.$1 == page);
    final selected = active >= 0
        ? active
        : destinations.indexWhere((e) => e.$1 == 'more');

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        leadingWidth: 62,
        leading: history.isNotEmpty
            ? IconButton(
                onPressed: goBack,
                icon: Icon(Icons.arrow_back, color: accentColor(context)),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              )
            : Padding(
                padding: const EdgeInsets.only(left: 15, top: 12, bottom: 12),
                child: const BrandLogo(size: 42),
              ),
        titleSpacing: 6,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SafeLab',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 19),
            ),
            Text(
              sectionTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: mutedColor(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          ThemeToggleButton(state: state, onPressed: widget.onToggleTheme),
          LanguageToggleButton(
            state: state,
            onPressed: widget.onToggleLanguage,
          ),
          IconButton(
            onPressed: () => navigate('profile'),
            tooltip: state.t('Open my profile', 'Abrir mi perfil'),
            icon: CircleAvatar(
              radius: 17,
              backgroundColor: SafeLabPalette.blue,
              child: Text(
                field(state.user ?? {}, 'initials', 'SL'),
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected < 0 ? 0 : selected,
        onDestinationSelected: (index) => selectPage(destinations[index].$1),
        destinations: destinations
            .map(
              (item) =>
                  NavigationDestination(icon: Icon(item.$3), label: item.$2),
            )
            .toList(),
      ),
    );
  }
}
