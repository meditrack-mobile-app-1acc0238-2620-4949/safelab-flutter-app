import 'package:flutter/material.dart';

import '../alerts_incidents/domain/alert_actions.dart';
import '../alerts_incidents/presentation/acknowledge_panel.dart';
import '../alerts_incidents/presentation/alert_views.dart';
import '../dashboard_insights/presentation/dashboard_screen.dart';
import '../identity_access/presentation/access_draft.dart';
import '../identity_access/presentation/platform/company_screen.dart';
import '../identity_access/presentation/platform/platform_navigation.dart';
import '../identity_access/presentation/platform/platform_sections.dart';
import '../identity_access/presentation/platform/platform_tabs.dart';
import '../identity_access/presentation/platform/platform_views.dart';
import '../identity_access/domain/platform_scope.dart';
import '../identity_access/presentation/users_screen.dart';
import '../remote_actuation/domain/remote_command.dart';
import '../remote_actuation/presentation/remote_command_panel.dart';
import '../remote_actuation/presentation/remote_views.dart';
import '../shared/application/sync_controller.dart';
import '../shared/domain/data_record.dart';
import '../shared/domain/session_user.dart';
import '../shared/domain/workspace.dart';
import '../shared/presentation/collection_view.dart';
import '../shared/presentation/record_action.dart';
import '../shared/presentation/record_detail_dialog.dart';
import '../shared/presentation/records_screen.dart';
import '../shared/widgets/safelab_widgets.dart';
import '../subscription_billing/presentation/billing_screen.dart';
import '../subscription_billing/presentation/invoice_views.dart';
import '../user_profiles/presentation/profile_screen.dart';
import 'app_state.dart';
import 'app_theme.dart';
import 'appearance_controls.dart';
import 'destinations.dart';
import 'discard_dialog.dart';
import 'entries.dart';
import 'more_screen.dart';
import 'record_actions.dart';
import 'services.dart';
import 'shell_banners.dart';
import 'shell_dialogs.dart';
import 'sync_banner.dart';

/// Frame of the signed-in app: top bar, bottom bar and the open screens. It
/// keeps the data up to date while it is on screen.
class SafeLabShell extends StatefulWidget {
  const SafeLabShell({
    super.key,
    required this.state,
    required this.workspace,
    required this.services,
    required this.onRefresh,
    required this.onChange,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    required this.onSignOut,
  });
  final SafeLabState state;
  final Workspace workspace;

  final SafeLabServices services;

  /// Loads the data of the session again.
  final Future<void> Function() onRefresh;

  /// Sends a change and returns whether the server saved it. Failures that keep
  /// the session are thrown.
  final Future<bool> Function(Future<void> Function() send) onChange;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;
  final VoidCallback onSignOut;

  @override
  State<SafeLabShell> createState() => _SafeLabShellState();
}

class _SafeLabShellState extends State<SafeLabShell>
    with WidgetsBindingObserver {
  static const _framePageKey = ValueKey('frame');
  static const _tabPageKey = ValueKey('tab');
  static const _profilePageKey = ValueKey('profile');
  static const _discardPageKey = ValueKey('discard');

  /// The frame and the record dialog above it.
  final _frameNavigator = GlobalKey<NavigatorState>();

  /// The screens between the bars, and the menus they open.
  final _screenNavigator = GlobalKey<NavigatorState>();

  /// Whether [_screenNavigator] has something to close.
  bool _screenCanPop = false;

  MainTab _selectedTab = MainTab.home;
  MoreSection? _section;
  bool _profileOpen = false;

  /// The record shown in a dialog. Its fields are read again on every build, so
  /// that the dialog follows the latest data.
  ({CollectionView view, String id})? _detail;

  /// A dialog about a change of one record.
  ShellDialog? _dialog;

  /// Tab of the platform console, and the screens open above it.
  PlatformTab _platformTab = PlatformTab.overview;
  List<PlatformRoute> _routes = const [];

  /// Unsaved access changes of an employee.
  final _access = AccessDraft();

  /// What to do if the user confirms that they are lost, and whether that
  /// leaves the screen.
  ({bool leaving, VoidCallback then})? _discard;

  /// While a change is on its way, no other one can be sent.
  bool _sending = false;
  ChangeNotice? _notice;

  /// Lives as long as the shell, that is, as long as the session.
  late final SyncController _sync;

  @override
  void initState() {
    super.initState();
    _sync = SyncController(
      load: () => widget.onRefresh(),
      onChanged: () {
        if (mounted) setState(() {});
      },
    );
    WidgetsBinding.instance.addObserver(this);
    // The data was just loaded by the sign-in. If the app is not in use by now,
    // the updates start when it returns.
    if (_inUse(WidgetsBinding.instance.lifecycleState)) _sync.start();
  }

  /// Visible, even if something like a system dialog covers it.
  static bool _inUse(AppLifecycleState? lifecycle) =>
      lifecycle == null ||
      lifecycle == AppLifecycleState.resumed ||
      lifecycle == AppLifecycleState.inactive;

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) {
      _sync.resume();
    } else if (!_inUse(lifecycle)) {
      _sync.pause();
    }
  }

  /// Forgets what newer data no longer allows or contains.
  @override
  void didUpdateWidget(SafeLabShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_section != null && !sectionsFor(_user).contains(_section)) {
      _section = null;
    }
    _forgetClosedCompanies();
    if (_detailRecord == null) _detail = null;
    if (_dialog != null && _dialogContent == null) _dialog = null;
    if (!identical(oldWidget.workspace, widget.workspace) &&
        !widget.workspace.isOffline) {
      _access.receive(widget.workspace);
    }
    if (_section != MoreSection.users) _access.open(null);
    if (!_access.hasChanges(widget.workspace)) _discard = null;
    // Newer data from the server makes that warning obsolete.
    if (_notice is ChangeSavedNotRefreshed &&
        !identical(oldWidget.workspace, widget.workspace) &&
        !widget.workspace.isOffline) {
      _notice = null;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sync.dispose();
    super.dispose();
  }

  SessionUser get _user => widget.workspace.user;

  /// Closes a company that newer data no longer contains, with what is above it.
  void _forgetClosedCompanies() {
    final companies = {
      for (final company in widget.workspace.of(RecordCollection.organizations))
        company.id,
    };
    final gone = _routes.indexWhere(
      (route) => switch (route) {
        CompanyRoute(:final organizationId) => !companies.contains(
          organizationId,
        ),
        ListRoute(:final organizationId?) => !companies.contains(
          organizationId,
        ),
        _ => false,
      },
    );
    if (gone >= 0) _routes = _routes.sublist(0, gone);
  }

  DataRecord? get _detailRecord {
    final detail = _detail;
    if (detail == null) return null;
    for (final record in widget.workspace.of(detail.view.collection)) {
      if (record.id == detail.id) return record;
    }
    return null;
  }

  /// Nothing can be changed while showing the copy saved on the device.
  bool get _online => !widget.workspace.isOffline;

  SubmitChange? get _onSubmit => _sending ? null : _submit;

  /// The devices this user can send commands to now.
  List<DataRecord> get _commandable =>
      _online && _user.can(Permissions.actuationExecute)
      ? [
          for (final actuator in widget.workspace.of(
            RecordCollection.actuators,
          ))
            if (acceptsCommands(actuator)) actuator,
        ]
      : const [];

  Widget? get _dialogContent {
    final dialog = _dialog;
    return dialog == null
        ? null
        : buildShellDialog(
            dialog,
            state: widget.state,
            workspace: widget.workspace,
            services: widget.services,
            // A dialog disables itself while it sends.
            onSubmit: _submit,
            onClose: () => setState(() => _dialog = null),
          );
  }

  static LocalKey _dialogKey(ShellDialog dialog) =>
      ValueKey<ShellDialog>(dialog);

  void _openDialog(DialogKind kind, RecordCollection collection, String id) =>
      setState(() => _dialog = (kind: kind, collection: collection, id: id));

  /// The platform administrator has the tabs of the console instead.
  List<MainTab> get _tabs => _user.isPlatformAdmin ? const [] : tabsFor(_user);

  /// A tab without permission falls back to More, as in Android.
  MainTab get _tab =>
      _tabs.contains(_selectedTab) ? _selectedTab : MainTab.more;

  bool get _hasOpenScreen =>
      _profileOpen || _section != null || _routes.isNotEmpty;

  bool get _canGoBack =>
      _screenCanPop ||
      _detail != null ||
      _dialog != null ||
      _discard != null ||
      _hasOpenScreen ||
      !_isAtHome;

  bool get _isAtHome => _user.isPlatformAdmin
      ? _platformTab == PlatformTab.overview
      : _tab == MainTab.home || !_tabs.contains(MainTab.home);

  /// Changes the open screens and, if they did change, loads the latest data.
  void _navigate(VoidCallback change) {
    (Object?, Object?, bool, Object, Object) screens() =>
        (_selectedTab, _section, _profileOpen, _platformTab, _routes);
    final before = screens();
    setState(change);
    if (before != screens()) {
      _notice = null;
      _sync.refresh();
    }
  }

  /// Sends one change and then loads the data again, since only that shows what
  /// the server saved. The change is never repeated.
  Future<bool> _submit(
    Future<void> Function() send, {
    void Function(Object error)? onFailure,
  }) async {
    if (_sending || !_online) return false;
    setState(() {
      _sending = true;
      _notice = null;
    });
    try {
      if (!await widget.onChange(send)) return false;
      final refreshed = await _sync.refreshAfterWrite();
      if (mounted && !refreshed) _notice = const ChangeSavedNotRefreshed();
      return true;
    } on Exception catch (error) {
      if (mounted) {
        if (onFailure == null) {
          _notice = ChangeFailed(error);
        } else {
          onFailure(error);
        }
        _sync.refresh();
      }
      return false;
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// Closes what is on top: the record, a menu, the profile or the section of
  /// More, and then returns to Home.
  void _goBack() {
    for (final navigator in [_frameNavigator, _screenNavigator]) {
      if (navigator.currentState?.canPop() ?? false) {
        // A dialog that is saving refuses to close.
        navigator.currentState!.maybePop();
        return;
      }
    }
    _navigate(() {
      _selectedTab = MainTab.home;
      _platformTab = PlatformTab.overview;
    });
  }

  /// Notices menus, which open and close without changing this state.
  bool _onScreenNavigation(NavigationNotification _) {
    final canPop = _screenNavigator.currentState?.canPop() ?? false;
    if (canPop != _screenCanPop) setState(() => _screenCanPop = canPop);
    return true;
  }

  /// A menu belongs to the screen that opened it.
  void _closeMenus() => _screenNavigator.currentState?.popUntil(
    (route) => route.settings is Page,
  );

  /// Runs [then] at once, or after confirming that unsaved changes are lost.
  void _guard(VoidCallback then, {bool leaving = true}) {
    if (_access.hasChanges(widget.workspace)) {
      setState(() => _discard = (leaving: leaving, then: then));
    } else {
      then();
    }
  }

  void _selectTab(MainTab tab) {
    _closeMenus();
    _guard(
      () => _navigate(() {
        _access.open(null);
        _selectedTab = tab;
        _section = null;
        _profileOpen = false;
      }),
    );
  }

  void _openSection(MoreSection section) {
    _closeMenus();
    void open() => _navigate(() {
      if (section != _section) _access.open(null);
      _section = section;
      _profileOpen = false;
    });
    // Coming back to the same section loses nothing.
    if (section == _section) {
      open();
    } else {
      _guard(open);
    }
  }

  void _openEmployee(String id) => setState(() => _access.open(id));

  void _closeEmployee() => _guard(() => setState(() => _access.open(null)));

  void _discardPermissions() =>
      _guard(() => setState(() => _access.permissions = null), leaving: false);

  void _openProfile() {
    _closeMenus();
    _navigate(() => _profileOpen = true);
  }

  void _selectPlatformTab(PlatformTab tab) {
    _closeMenus();
    _navigate(() {
      _platformTab = tab;
      if (_routes.isNotEmpty) _routes = const [];
      _profileOpen = false;
    });
  }

  void _openRoute(PlatformRoute route) {
    _closeMenus();
    _navigate(() => _routes = [..._routes, route]);
  }

  /// The profile of the platform administrator leads to every subscription.
  void _openSubscriptions() {
    _closeMenus();
    _navigate(() {
      _platformTab = PlatformTab.more;
      _routes = const [SectionRoute(PlatformSection.subscriptions)];
      _profileOpen = false;
    });
  }

  void _openRecord(CollectionView view, DataRecord record) =>
      setState(() => _detail = (view: view, id: record.id));

  String get _title {
    final t = widget.state.t;
    if (_profileOpen) return t('My profile', 'Mi perfil');
    if (_user.isPlatformAdmin) return _platformTitle;
    final section = _section;
    return section == null
        ? t(_tab.en, _tab.es)
        : t(section.titleEn, section.titleEs);
  }

  String get _platformTitle {
    final t = widget.state.t;
    return switch (_routes.lastOrNull) {
      null => switch (_platformTab) {
        PlatformTab.more => t(
          'Platform administration',
          'Administración de plataforma',
        ),
        final tab => t(tab.en, tab.es),
      },
      SectionRoute(:final section) => t(section.en, section.es),
      CompanyRoute(:final organizationId) =>
        widget.workspace
                .of(RecordCollection.organizations)
                .where((company) => company.id == organizationId)
                .firstOrNull
                ?.text('name') ??
            '',
      ListRoute() => t('All records', 'Todos los registros'),
    };
  }

  /// Content of the selected tab, under any open screen.
  Widget get _tabScreen {
    final state = widget.state;
    if (_user.isPlatformAdmin) return _platformTabScreen;
    VoidCallback? open(MainTab tab) =>
        _tabs.contains(tab) ? () => _selectTab(tab) : null;
    return switch (_tab) {
      MainTab.home => DashboardScreen(
        state: state,
        workspace: widget.workspace,
        onOpenRecord: _openRecord,
        onOpenSensors: open(MainTab.sensors),
        onOpenAlerts: open(MainTab.alerts),
      ),
      MainTab.more => MoreScreen(
        state: state,
        user: _user,
        onOpenSection: _openSection,
        onOpenProfile: _openProfile,
        onSignOut: widget.onSignOut,
      ),
      final tab => _records(tab.views, tab.entry),
    };
  }

  Widget get _platformTabScreen {
    final state = widget.state;
    final workspace = widget.workspace;
    return switch (_platformTab) {
      PlatformTab.overview => PlatformOverviewScreen(
        state: state,
        workspace: workspace,
        onOpen: _openRoute,
        onOpenRecord: _openRecord,
      ),
      PlatformTab.companies => CompaniesScreen(
        state: state,
        workspace: workspace,
        onOpen: _openRoute,
      ),
      PlatformTab.activity => PlatformActivityScreen(
        state: state,
        workspace: workspace,
        onOpen: _openRoute,
        onOpenRecord: _openRecord,
      ),
      PlatformTab.more => PlatformMoreScreen(
        state: state,
        onOpen: _openRoute,
        onOpenProfile: _openProfile,
        onSignOut: widget.onSignOut,
      ),
    };
  }

  Widget _platformScreen(PlatformRoute route) => switch (route) {
    SectionRoute(:final section) => PlatformSectionScreen(
      state: widget.state,
      workspace: widget.workspace,
      section: section,
      onOpen: _openRoute,
      onOpenRecord: _openRecord,
    ),
    CompanyRoute() => CompanyScreen(
      state: widget.state,
      workspace: widget.workspace,
      route: route,
      onOpen: _openRoute,
      onOpenRecord: _openRecord,
      onChangeTab: _sync.refresh,
    ),
    ListRoute(:final collection, :final organizationId) => RecordsScreen(
      state: widget.state,
      workspace: organizationId == null
          ? widget.workspace
          : companyWorkspace(widget.workspace, organizationId),
      views: [platformListView(collection)],
      heading: widget.state.t('All records', 'Todos los registros'),
      description: widget.state.t(
        'Search, inspect and export records.',
        'Busca, consulta y exporta registros.',
      ),
      onOpenRecord: _openRecord,
      onChangeList: _sync.refresh,
      actionsFor: _actions,
      onSubmit: _onSubmit,
    ),
  };

  /// The changes offered on the records of a list.
  List<RecordAction> Function(CollectionView view, DataRecord record)?
  get _actions => _online
      ? (view, record) => recordActions(
          view.collection,
          record,
          _user,
          widget.services,
          open: (kind) => _openDialog(kind, view.collection, record.id),
        )
      : null;

  Widget _records(List<CollectionView> views, EntryKind? entry) =>
      RecordsScreen(
        state: widget.state,
        workspace: widget.workspace,
        views: views,
        onOpenRecord: _openRecord,
        onChangeList: _sync.refresh,
        actionsFor: _actions,
        entry: _online
            ? entryOption(entry, widget.workspace, widget.services)
            : null,
        onSubmit: _onSubmit,
        footer: _panels(views),
      );

  /// Shortcuts to changes, below the lists of some screens.
  List<Widget> _panels(List<CollectionView> views) => [
    if (_online && views.contains(alertsView))
      AcknowledgePanel(
        state: widget.state,
        alerts: [
          for (final alert in widget.workspace.of(RecordCollection.alerts))
            if (alertActions(alert, _user).contains(AlertAction.acknowledge))
              alert,
        ],
        gateway: widget.services.alerts,
        onSubmit: _onSubmit,
      ),
    if (views.contains(actuatorsView))
      RemoteCommandPanel(
        state: widget.state,
        actuators: _commandable,
        onChoose: _sending
            ? null
            : (actuator) => _openDialog(
                DialogKind.command,
                RecordCollection.actuators,
                actuator.id,
              ),
      ),
  ];

  Widget _sectionScreen(MoreSection section) => switch (section) {
    MoreSection.users => UsersScreen(
      state: widget.state,
      workspace: widget.workspace,
      draft: _access,
      gateway: widget.services.administration,
      onSave: _online ? _onSubmit : null,
      onOpenEmployee: _openEmployee,
      onCloseEmployee: _closeEmployee,
      onDiscard: _discardPermissions,
      onDraftChanged: () => setState(() {}),
    ),
    MoreSection.billing => BillingScreen(
      state: widget.state,
      workspace: widget.workspace,
      onOpenInvoice: (invoice) => _openRecord(invoicesView, invoice),
    ),
    _ => _records(section.views, section.entry),
  };

  /// Screens from bottom to top: the tab, a section of More and the profile.
  List<Page<void>> get _pages {
    final state = widget.state;
    final user = _user;
    final section = _section;
    return [
      MaterialPage(
        key: _tabPageKey,
        // Another tab is another screen, which starts at the top.
        child: _PageSurface(
          key: ValueKey(user.isPlatformAdmin ? _platformTab : _tab),
          child: _tabScreen,
        ),
      ),
      for (final route in _routes)
        MaterialPage(
          key: ObjectKey(route),
          child: _PageSurface(child: _platformScreen(route)),
        ),
      if (section != null)
        MaterialPage(
          key: ValueKey(section),
          child: _PageSurface(child: _sectionScreen(section)),
        ),
      if (_profileOpen)
        MaterialPage(
          key: _profilePageKey,
          child: _PageSurface(
            child: ProfileScreen(
              state: state,
              user: user,
              gateway: widget.services.profile,
              onSave: _online ? _onSubmit : null,
              onOpenSubscription: user.isManager
                  ? () => _openSection(MoreSection.billing)
                  : user.isPlatformAdmin
                  ? _openSubscriptions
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
      _navigate(() => _profileOpen = false);
    } else if (section != null && page.key == ValueKey(section)) {
      _navigate(() => _section = null);
    } else if (_routes.isNotEmpty && page.key == ObjectKey(_routes.last)) {
      _navigate(() => _routes = _routes.sublist(0, _routes.length - 1));
    } else if (page.key == _discardPageKey) {
      if (_discard != null) setState(() => _discard = null);
    } else if (page is _DialogPage) {
      final dialog = _dialog;
      final detail = _detail;
      if (dialog != null && page.key == _dialogKey(dialog)) {
        setState(() => _dialog = null);
      } else if (detail != null &&
          page.key == ValueKey((detail.view.collection, detail.id))) {
        setState(() => _detail = null);
      }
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
    final detail = _detail;
    final record = _detailRecord;
    final dialog = _dialog;
    final dialogContent = _dialogContent;
    final discard = _discard;
    // The system back button follows the same order as the one in the top bar.
    // This PopScope is the only one that decides what it does, so the reports of
    // the nested navigators stop here instead of reaching Android.
    return PopScope(
      canPop: !_canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: NotificationListener<NavigationNotification>(
        onNotification: (_) => true,
        // The record dialog covers the whole frame, bars included.
        child: Navigator(
          key: _frameNavigator,
          pages: [
            MaterialPage(key: _framePageKey, child: _frame(context)),
            if (detail != null && record != null)
              _DialogPage(
                key: ValueKey((detail.view.collection, detail.id)),
                child: RecordDetailDialog(
                  state: state,
                  view: detail.view,
                  record: record,
                ),
              ),
            if (dialog != null && dialogContent != null)
              _DialogPage(key: _dialogKey(dialog), child: dialogContent),
            if (discard != null)
              _DialogPage(
                key: _discardPageKey,
                child: DiscardDialog(
                  state: state,
                  leaving: discard.leaving,
                  onDiscard: () {
                    setState(() {
                      _discard = null;
                      // The changes are given up before doing what was asked.
                      if (discard.leaving) {
                        _access.open(_access.employeeId);
                      }
                    });
                    discard.then();
                  },
                  onKeep: () => setState(() => _discard = null),
                ),
              ),
          ],
          onDidRemovePage: _forgetPage,
        ),
      ),
    );
  }

  Widget _frame(BuildContext context) {
    final state = widget.state;
    final tabs = _tabs;
    final syncError = _sync.error;
    final notice = _notice;
    final offlineSince = widget.workspace.offlineSince;
    return Scaffold(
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
                _user.initials,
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
      body: Column(
        children: [
          if (_sync.showsProgress || _sending)
            LinearProgressIndicator(
              semanticsLabel: state.t('Updating data', 'Actualizando datos'),
            ),
          if (syncError != null || offlineSince != null || notice != null)
            // With large text the messages scroll instead of taking the room
            // of the screen below them.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .35,
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (notice != null)
                      ChangeBanner(
                        state: state,
                        notice: notice,
                        onClose: () => setState(() => _notice = null),
                      ),
                    if (offlineSince != null)
                      OfflineBanner(state: state, since: offlineSince),
                    // The console only says why: it updates on its own.
                    if (syncError != null)
                      SyncBanner(
                        state: state,
                        error: syncError,
                        onRetry: _user.isPlatformAdmin ? null : _sync.refresh,
                      ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: NotificationListener<NavigationNotification>(
              onNotification: _onScreenNavigation,
              child: Navigator(
                key: _screenNavigator,
                pages: _pages,
                onDidRemovePage: _forgetPage,
              ),
            ),
          ),
        ],
      ),
      // A bar needs at least two destinations.
      bottomNavigationBar: _user.isPlatformAdmin
          ? NavigationBar(
              selectedIndex: _platformTab.index,
              onDestinationSelected: (index) =>
                  _selectPlatformTab(PlatformTab.values[index]),
              destinations: [
                for (final tab in PlatformTab.values)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    label: state.t(tab.en, tab.es),
                  ),
              ],
            )
          : tabs.length < 2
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

/// A dialog that is part of the pages of a navigator, so that it is rebuilt with
/// the latest data and closed when its record disappears.
class _DialogPage extends Page<void> {
  const _DialogPage({super.key, required this.child});
  final Widget child;

  @override
  Route<void> createRoute(BuildContext context) => DialogRoute<void>(
    context: context,
    settings: this,
    // Read from the route, which receives each new version of the page.
    builder: (context) =>
        (ModalRoute.settingsOf(context)! as _DialogPage).child,
  );
}
