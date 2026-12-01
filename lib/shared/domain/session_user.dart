/// Permissions this app checks, with the names used by the API.
abstract final class Permissions {
  static const dashboardView = 'dashboard.view';
  static const sensorsView = 'sensors.view';
  static const incidentsView = 'incidents.view';
  static const maintenanceView = 'maintenance.view';
  static const assetsView = 'assets.view';
  static const complianceView = 'compliance.view';
  static const actuationView = 'actuation.view';
  static const reportsView = 'reports.view';
  static const auditView = 'audit.view';
  static const alertsAcknowledge = 'alerts.acknowledge';
  static const incidentsCreate = 'incidents.create';
  static const incidentsResolve = 'incidents.resolve';
  static const complianceManage = 'compliance.manage';
  static const actuationExecute = 'actuation.execute';
  static const assetsManage = 'assets.manage';
  static const sensorsConfigure = 'sensors.configure';
  static const maintenanceManage = 'maintenance.manage';
  static const reportsExport = 'reports.export';
}

/// The signed-in person, as described by the server.
class SessionUser {
  const SessionUser({
    required this.id,
    required this.role,
    this.username = '',
    this.email = '',
    this.firstName = '',
    this.lastName = '',
    this.phone = '',
    this.age = '',
    this.city = '',
    this.jobTitle = '',
    this.organizationName = '',
    this.organizationId = '',
    this.segment = '',
    this.permissions = const {},
    this.fullName = '',
    this.facilityIds = const [],
  });

  final String id;
  final String role;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String phone;
  final String age;
  final String city;
  final String jobTitle;
  final String organizationName;

  /// Empty for a platform administrator.
  final String organizationId;

  /// Business segment of the organization, which decides the roles it invites.
  final String segment;

  /// Name as the server writes it, used where a record names a person.
  final String fullName;

  /// Facilities assigned to the person.
  final List<String> facilityIds;

  /// Effective permissions computed by the server, which checks them again on
  /// every request.
  final Set<String> permissions;

  bool get isPlatformAdmin => role == 'platformAdmin';
  bool get isManager => role == 'organizationAdmin';
  bool can(String permission) => permissions.contains(permission);

  /// The facility new records are registered in, or empty without one.
  String get firstFacility => facilityIds.isEmpty ? '' : facilityIds.first;

  /// First name and surname, with the second ones abbreviated: "Ana M. Rojas T.".
  String get displayName =>
      [..._abbreviated(firstName), ..._abbreviated(lastName)].join(' ');

  /// Two letters for the avatar, chosen like the Android app does.
  String get initials {
    final names = _words(firstName);
    final first = names.isEmpty ? 'S' : names.first[0];
    final String second;
    if (lastName.trim().isNotEmpty) {
      second = lastName.trim()[0];
    } else if (names.length > 1) {
      second = names[1][0];
    } else if (names.isNotEmpty && names.first.length > 1) {
      second = names.first[1];
    } else {
      second = 'L';
    }
    return '$first$second'.toUpperCase();
  }

  static List<String> _words(String text) =>
      text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  static List<String> _abbreviated(String names) {
    final words = _words(names);
    return [
      if (words.isNotEmpty) words.first,
      if (words.length > 1) '${words[1][0].toUpperCase()}.',
    ];
  }
}
