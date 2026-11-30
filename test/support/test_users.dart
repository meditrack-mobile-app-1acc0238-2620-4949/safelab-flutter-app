import 'package:safelab_flutter_app/shared/domain/session_user.dart';

const _everyRole = {
  'dashboard.view',
  'assets.view',
  'sensors.view',
  'incidents.view',
  'incidents.create',
};

/// Default permissions of each organization role, as in the API catalog.
const defaultPermissions = <String, Set<String>>{
  'organizationAdmin': {
    ..._everyRole,
    'maintenance.view',
    'compliance.view',
    'actuation.view',
    'reports.view',
    'audit.view',
  },
  'bioclinicalCoordinator': {
    ..._everyRole,
    'maintenance.view',
    'compliance.view',
    'reports.view',
  },
  'pharmaOperationsCoordinator': {
    ..._everyRole,
    'maintenance.view',
    'compliance.view',
    'reports.view',
    'assets.manage',
  },
  'labTechnician': _everyRole,
  'pharmaTechnician': _everyRole,
  'complianceOfficer': {
    ..._everyRole,
    'maintenance.view',
    'compliance.view',
    'reports.view',
    'audit.view',
  },
  'maintenanceOperator': {..._everyRole, 'maintenance.view', 'actuation.view'},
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
  permissions: permissions ?? defaultPermissions[role] ?? const {},
);
