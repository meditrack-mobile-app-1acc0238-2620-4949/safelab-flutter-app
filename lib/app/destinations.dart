import '../alerts_incidents/presentation/alert_views.dart';
import '../audit_traceability/presentation/audit_views.dart';
import '../environmental_compliance/presentation/compliance_views.dart';
import '../equipment_maintenance/presentation/maintenance_views.dart';
import '../facility_assets/presentation/facility_views.dart';
import '../remote_actuation/presentation/remote_views.dart';
import '../reporting_analytics/presentation/report_views.dart';
import '../sensor_monitoring/presentation/sensor_views.dart';
import '../shared/domain/session_user.dart';
import '../shared/presentation/collection_view.dart';

/// The records a screen lets the user add.
enum EntryKind { sensor, maintenance, incident, asset, report }

/// Destinations of the bottom bar, in the order Android shows them.
enum MainTab {
  home(Permissions.dashboardView, 'Home', 'Inicio'),
  sensors(Permissions.sensorsView, 'Sensors', 'Sensores', [
    sensorsView,
  ], EntryKind.sensor),
  alerts(Permissions.incidentsView, 'Alerts', 'Alertas', [
    alertsView,
    incidentsView,
  ], EntryKind.incident),
  equipment(Permissions.maintenanceView, 'Equipment', 'Equipos', [
    equipmentView,
    maintenanceView,
  ], EntryKind.maintenance),
  more(null, 'More', 'Más');

  const MainTab(
    this.permission,
    this.en,
    this.es, [
    this.views = const [],
    this.entry,
  ]);

  /// `null` for the tab everyone has.
  final String? permission;
  final String en;
  final String es;

  /// Record lists of the tab. Home and More have screens of their own.
  final List<CollectionView> views;
  final EntryKind? entry;
}

/// Screens opened from the More tab.
enum MoreSection {
  facilities(
    permission: Permissions.assetsView,
    titleEn: 'Facilities & assets',
    titleEs: 'Sedes y activos',
    views: [facilitiesView, assetsView],
    entry: EntryKind.asset,
  ),
  compliance(
    permission: Permissions.complianceView,
    titleEn: 'Compliance',
    titleEs: 'Cumplimiento',
    cardEn: 'Environmental compliance',
    cardEs: 'Cumplimiento ambiental',
    views: [
      complianceRulesView,
      complianceEvaluationsView,
      complianceViolationsView,
    ],
  ),
  remote(
    permission: Permissions.actuationView,
    titleEn: 'Remote control',
    titleEs: 'Control remoto',
    views: [actuatorsView, remoteCommandsView],
  ),
  reports(
    permission: Permissions.reportsView,
    titleEn: 'Reports & analytics',
    titleEs: 'Reportes y análisis',
    views: [reportsView],
    entry: EntryKind.report,
  ),
  audit(
    permission: Permissions.auditView,
    titleEn: 'Audit trail',
    titleEs: 'Auditoría',
    cardEn: 'Audit & traceability',
    cardEs: 'Auditoría y trazabilidad',
    views: [auditLogsView],
  ),
  users(
    managerOnly: true,
    titleEn: 'Users & permissions',
    titleEs: 'Usuarios y permisos',
    descriptionEn: 'Manage employees, invitations and access',
    descriptionEs: 'Administra empleados, invitaciones y accesos',
  ),
  billing(
    managerOnly: true,
    titleEn: 'Subscription & billing',
    titleEs: 'Suscripción y pagos',
    descriptionEn: 'Plan, seats and invoices',
    descriptionEs: 'Plan, cupos y recibos',
  );

  const MoreSection({
    this.permission,
    this.managerOnly = false,
    required this.titleEn,
    required this.titleEs,
    String? cardEn,
    String? cardEs,
    this.descriptionEn = '',
    this.descriptionEs = '',
    this.views = const [],
    this.entry,
  }) : cardEn = cardEn ?? titleEn,
       cardEs = cardEs ?? titleEs;

  final String? permission;

  /// Reserved to the general manager, whatever the permissions are.
  final bool managerOnly;

  /// Title of the screen.
  final String titleEn;
  final String titleEs;

  /// Name and description on the More tab.
  final String cardEn;
  final String cardEs;
  final String descriptionEn;
  final String descriptionEs;

  /// Record lists of the section, empty while it is not available.
  final List<CollectionView> views;
  final EntryKind? entry;
}

List<MainTab> tabsFor(SessionUser user) => [
  for (final tab in MainTab.values)
    if (tab.permission == null || user.can(tab.permission!)) tab,
];

List<MoreSection> sectionsFor(SessionUser user) => [
  for (final section in MoreSection.values)
    if (section.managerOnly ? user.isManager : user.can(section.permission!))
      section,
];
