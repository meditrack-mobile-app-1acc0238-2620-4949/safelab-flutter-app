import '../../shared/domain/data_record.dart';
import 'permission_catalog.dart';

const managerRole = 'organizationAdmin';

/// The employees of an organization. The general manager is not one of them.
List<DataRecord> employeesOf(
  Iterable<DataRecord> users,
  String organizationId,
) => [
  for (final user in users)
    if (user.text('organizationId') == organizationId &&
        user.text('role') != managerRole)
      user,
];

/// What an employee can do now: the manager's choice if there is one, and the
/// defaults of the role otherwise, never beyond what the role may receive.
Set<String> employeePermissions(
  DataRecord employee,
  Map<String, Set<String>> overrides,
) {
  final role = employee.text('role');
  final grantable = grantableRolePermissions[role] ?? const <String>{};
  final granted =
      overrides[employee.id] ??
      defaultRolePermissions[role] ??
      const <String>{};
  return {
    for (final permission in allPermissions)
      if (grantable.contains(permission) && granted.contains(permission))
        permission,
  };
}

/// Equipment and sensors assigned to an employee.
Set<String> assignedResources(DataRecord employee) {
  final ids = employee.fields['resourceIds'];
  return ids is List ? ids.whereType<String>().toSet() : const {};
}

/// Facilities assigned to an employee.
List<String> assignedFacilities(DataRecord employee) {
  final ids = employee.fields['facilityIds'];
  return ids is List ? ids.whereType<String>().toList() : const [];
}
