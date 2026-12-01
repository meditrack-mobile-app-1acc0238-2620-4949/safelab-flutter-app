import 'package:flutter/foundation.dart' show setEquals;

import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../domain/organization_staff.dart';

/// The unsaved changes of an employee's access. The shell keeps it, so that it
/// survives updates of the data and can ask before it is lost.
class AccessDraft {
  /// The employee being edited, `null` while the editor is closed.
  String? employeeId;

  /// Chosen values, `null` while they are those of the server.
  Set<String>? permissions;
  Set<String>? resources;

  /// What was just saved, until newer data arrives.
  Set<String>? savedPermissions;
  Set<String>? savedResources;

  /// Opens the editor of [id], or closes it, discarding any change.
  void open(String? id) {
    employeeId = id;
    permissions = resources = savedPermissions = savedResources = null;
  }

  DataRecord? employee(Workspace workspace) {
    for (final employee in employeesOf(
      workspace.of(RecordCollection.users),
      workspace.user.organizationId,
    )) {
      if (employee.id == employeeId) return employee;
    }
    return null;
  }

  Set<String> currentPermissions(DataRecord employee, Workspace workspace) =>
      savedPermissions ??
      employeePermissions(employee, workspace.permissionOverrides);

  Set<String> currentResources(DataRecord employee) =>
      savedResources ?? assignedResources(employee);

  bool permissionsChanged(DataRecord employee, Workspace workspace) {
    final chosen = permissions;
    return chosen != null &&
        !setEquals(chosen, currentPermissions(employee, workspace));
  }

  bool resourcesChanged(DataRecord employee) {
    final chosen = resources;
    return chosen != null && !setEquals(chosen, currentResources(employee));
  }

  /// Whether leaving now would lose something.
  bool hasChanges(Workspace workspace) {
    final edited = employee(workspace);
    return edited != null &&
        (permissionsChanged(edited, workspace) || resourcesChanged(edited));
  }

  /// Forgets what newer data from the server makes obsolete.
  void receive(Workspace workspace) {
    savedPermissions = savedResources = null;
    final edited = employee(workspace);
    if (edited == null) {
      open(null);
      return;
    }
    if (!permissionsChanged(edited, workspace)) permissions = null;
    if (!resourcesChanged(edited)) resources = null;
  }
}
