import 'package:flutter/material.dart';

import '../shared/domain/session_user.dart';
import '../shared/widgets/safelab_widgets.dart';
import '../user_profiles/presentation/profile_screen.dart';
import 'app_state.dart';
import 'app_theme.dart';
import 'appearance_controls.dart';
import 'destinations.dart';
import 'more_screen.dart';
import 'pending_screens.dart';

/// Frame of the signed-in app: top bar, bottom bar and a nested `Navigator`
/// with the open screens.
class SafeLabShell extends StatefulWidget {
  const SafeLabShell({
    super.key,
    required this.state,
    required this.user,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    required this.onSignOut,
  });
  final SafeLabState state;
  final SessionUser user;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;
  final VoidCallback onSignOut;

  @override
  State<SafeLabShell> createState() => _SafeLabShellState();
}

class _SafeLabShellState extends State<SafeLabShell> {
  static const _tabPageKey = ValueKey('tab');
  static const _profilePageKey = ValueKey('profile');

  MainTab _selectedTab = MainTab.home;
  MoreSection? _section;
  bool _profileOpen = false;

  /// The platform console arrives later; meanwhile that role only has its
  /// profile and the way out.
  List<MainTab> get _tabs =>
      widget.user.isPlatformAdmin ? const [] : tabsFor(widget.user);

  /// A tab without permission falls back to More, as in Android.
  MainTab get _tab =>
      _tabs.contains(_selectedTab) ? _selectedTab : MainTab.more;

  bool get _hasOpenScreen => _profileOpen || _section != null;

  bool get _canGoBack =>
      _hasOpenScreen || (_tab != MainTab.home && _tabs.contains(MainTab.home));

  /// Closes the profile, then the section of More, then returns to Home.
  void _goBack() => setState(() {
    if (_profileOpen) {
      _profileOpen = false;
    } else if (_section != null) {
      _section = null;
    } else {
      _selectedTab = MainTab.home;
    }
  });

  void _selectTab(MainTab tab) => setState(() {
    _selectedTab = tab;
    _section = null;
    _profileOpen = false;
  });

  void _openSection(MoreSection section) => setState(() {
    _section = section;
    _profileOpen = false;
  });

  void _openProfile() => setState(() => _profileOpen = true);

  String get _title {
    final t = widget.state.t;
    if (_profileOpen) return t('My profile', 'Mi perfil');
    if (widget.user.isPlatformAdmin) {
      return t('Platform console', 'Consola de plataforma');
    }
    final section = _section;
    return section == null
        ? t(_tab.en, _tab.es)
        : t(section.titleEn, section.titleEs);
  }

  /// Content of the selected tab, under any open screen.
  Widget get _tabScreen {
    final state = widget.state;
    final user = widget.user;
    if (user.isPlatformAdmin) {
      return PlatformPendingScreen(state: state, onSignOut: widget.onSignOut);
    }
    return switch (_tab) {
      MainTab.home => PendingScreen(
        state: state,
        title: state.t('Dashboard', 'Panel principal'),
        subtitle: user.organizationName,
      ),
      MainTab.more => MoreScreen(
        state: state,
        user: user,
        onOpenSection: _openSection,
        onOpenProfile: _openProfile,
        onSignOut: widget.onSignOut,
      ),
      final tab => PendingScreen(
        state: state,
        title: state.t(tab.en, tab.es),
        subtitle: user.organizationName,
      ),
    };
  }

  /// Screens from bottom to top: the tab, a section of More and the profile.
  List<Page<void>> get _pages {
    final state = widget.state;
    final user = widget.user;
    final section = _section;
    return [
      MaterialPage(
        key: _tabPageKey,
        // Another tab is another screen, which starts at the top.
        child: _PageSurface(key: ValueKey(_tab), child: _tabScreen),
      ),
      if (section != null)
        MaterialPage(
          key: ValueKey(section),
          child: _PageSurface(
            child: PendingScreen(
              state: state,
              title: state.t(section.titleEn, section.titleEs),
              subtitle: user.organizationName,
            ),
          ),
        ),
      if (_profileOpen)
        MaterialPage(
          key: _profilePageKey,
          child: _PageSurface(
            child: ProfileScreen(
              state: state,
              user: user,
              onOpenSubscription: user.isManager
                  ? () => _openSection(MoreSection.billing)
                  : null,
            ),
          ),
        ),
    ];
  }

  /// Keeps the state in step when a screen closes itself with `Navigator.pop`.
  void _forgetPage(Page<Object?> page) {
    final section = _section;
    if (page.key == _profilePageKey && _profileOpen) {
      setState(() => _profileOpen = false);
    } else if (section != null && page.key == ValueKey(section)) {
      setState(() => _section = null);
    }
  }

  static IconData _iconOf(MainTab tab) => switch (tab) {
    MainTab.home => Icons.home_rounded,
    MainTab.sensors => Icons.sensors_rounded,
    MainTab.alerts => Icons.notifications_outlined,
    MainTab.equipment => Icons.settings_outlined,
    MainTab.more => Icons.apps_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final tabs = _tabs;
    // The system back button follows the same order as the one in the top bar.
    return PopScope(
      canPop: !_canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 72,
          leadingWidth: 62,
          leading: _hasOpenScreen
              ? IconButton(
                  onPressed: _goBack,
                  icon: Icon(Icons.arrow_back, color: accentColor(context)),
                  tooltip: state.t('Back', 'Volver'),
                )
              : const Padding(
                  padding: EdgeInsets.only(left: 15, top: 12, bottom: 12),
                  child: BrandLogo(size: 42),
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
                _title,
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
              onPressed: _openProfile,
              tooltip: state.t('Open my profile', 'Abrir mi perfil'),
              icon: CircleAvatar(
                radius: 17,
                backgroundColor: SafeLabPalette.blue,
                child: Text(
                  widget.user.initials,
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
        // The PopScope above is the only one that decides what the system back
        // button does, so the nested navigator does not report to Android.
        body: NotificationListener<NavigationNotification>(
          onNotification: (_) => true,
          child: Navigator(pages: _pages, onDidRemovePage: _forgetPage),
        ),
        // A bar needs at least two destinations.
        bottomNavigationBar: tabs.length < 2
            ? null
            : NavigationBar(
                selectedIndex: tabs.indexOf(_tab),
                onDestinationSelected: (index) => _selectTab(tabs[index]),
                destinations: [
                  for (final tab in tabs)
                    NavigationDestination(
                      icon: Icon(_iconOf(tab)),
                      label: state.t(tab.en, tab.es),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Opaque background, so that screens do not show through during transitions.
class _PageSurface extends StatelessWidget {
  const _PageSurface({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Material(color: Theme.of(context).scaffoldBackgroundColor, child: child);
}
