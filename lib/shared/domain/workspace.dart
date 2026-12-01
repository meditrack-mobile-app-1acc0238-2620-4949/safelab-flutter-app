import 'data_record.dart';
import 'session_user.dart';

/// Collections of records of an organization, named as the server names them.
enum RecordCollection {
  facilities,
  assets,
  sensors,
  alerts,
  incidents,
  maintenanceRecords,
  actuators,
  remoteCommands,
  reports,
  auditLogs,
  complianceRules,
  complianceEvaluations,
  complianceViolations,

  /// The companies. Only the platform administrator sees more than their own.
  organizations,
  users,
  invitations,
  subscriptions,

  /// The receipts inside the subscriptions.
  invoices,
}

/// What the signed-in user may see, as the server sent it the last time.
class Workspace {
  const Workspace({
    required this.user,
    this.records = const {},
    this.offlineSince,
    this.permissionOverrides = const {},
  });

  final SessionUser user;

  /// The server only includes what the user is allowed to read.
  final Map<RecordCollection, List<DataRecord>> records;

  /// When the data was saved on the device, if it comes from that copy because
  /// the server cannot be reached. Nothing can be changed then.
  final DateTime? offlineSince;

  /// Permissions the general manager chose for some employees, by user. Only
  /// sent to managers.
  final Map<String, Set<String>> permissionOverrides;

  bool get isOffline => offlineSince != null;

  /// This workspace with [records] replaced by the copy saved at [since].
  Workspace offline({
    required DateTime since,
    required Map<RecordCollection, List<DataRecord>> records,
  }) => Workspace(
    user: user,
    records: {...this.records, ...records},
    offlineSince: since,
    permissionOverrides: permissionOverrides,
  );

  List<DataRecord> of(RecordCollection collection) =>
      records[collection] ?? const [];
}
