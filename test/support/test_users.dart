import 'package:safelab_flutter_app/shared/domain/session_user.dart';

const _everyRole = {
  'dashboard.view',
  'assets.view',
  'sensors.view',
  'incidents.view',
  'incidents.create',
};

const _coordinator = {
  ..._everyRole,
  'maintenance.view',
  'alerts.acknowledge',
  'incidents.resolve',
  'compliance.view',
  'reports.view',
};

/// Default permissions of each organization role, as in the API catalog.
const defaultPermissions = <String, Set<String>>{
  'organizationAdmin': {
    ..._coordinator,
    'users.view',
    'users.invite',
    'users.permissions.manage',
    'assets.manage',
    'maintenance.manage',
    'compliance.manage',
    'actuation.view',
    'reports.export',
    'audit.view',
  },
  'bioclinicalCoordinator': _coordinator,
  'pharmaOperationsCoordinator': {..._coordinator, 'assets.manage'},
  'labTechnician': _everyRole,
  'pharmaTechnician': _everyRole,
  'complianceOfficer': {
    ..._coordinator,
    'compliance.manage',
    'reports.export',
    'audit.view',
  },
  'maintenanceOperator': {
    ..._everyRole,
    'maintenance.view',
    'maintenance.manage',
    'actuation.view',
  },
};

/// An invented person with the default permissions of [role].
SessionUser testUser({
  String role = 'organizationAdmin',
  Set<String>? permissions,
}) => SessionUser(
  id: 'user-test',
  role: role,
  username: 'ana.test',
  email: 'ana@example.test',
  firstName: 'Ana María',
  lastName: 'Rojas Torres',
  phone: '999888777',
  organizationName: 'Test Laboratory',
  organizationId: 'org-1',
  segment: 'laboratory',
  fullName: 'Ana María Rojas Torres',
  facilityIds: const ['fac-1'],
  permissions: permissions ?? defaultPermissions[role] ?? const {},
);
