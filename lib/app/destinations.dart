import '../shared/domain/session_user.dart';

/// Destinations of the bottom bar, in the order Android shows them.
enum MainTab {
  home(Permissions.dashboardView, 'Home', 'Inicio'),
  sensors(Permissions.sensorsView, 'Sensors', 'Sensores'),
  alerts(Permissions.incidentsView, 'Alerts', 'Alertas'),
  equipment(Permissions.maintenanceView, 'Equipment', 'Equipos'),
  more(null, 'More', 'Más');

  const MainTab(this.permission, this.en, this.es);

  /// `null` for the tab everyone has.
  final String? permission;
  final String en;
  final String es;
}

/// Screens opened from the More tab.
enum MoreSection {
  facilities(
    permission: Permissions.assetsView,
    titleEn: 'Facilities & assets',
    titleEs: 'Sedes y activos',
  ),
  compliance(
    permission: Permissions.complianceView,
    titleEn: 'Compliance',
    titleEs: 'Cumplimiento',
    cardEn: 'Environmental compliance',
    cardEs: 'Cumplimiento ambiental',
  ),
  remote(
    permission: Permissions.actuationView,
    titleEn: 'Remote control',
    titleEs: 'Control remoto',
  ),
  reports(
    permission: Permissions.reportsView,
    titleEn: 'Reports & analytics',
    titleEs: 'Reportes y análisis',
  ),
  audit(
    permission: Permissions.auditView,
    titleEn: 'Audit trail',
    titleEs: 'Auditoría',
    cardEn: 'Audit & traceability',
    cardEs: 'Auditoría y trazabilidad',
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
