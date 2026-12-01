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
}

/// What the signed-in user may see, as the server sent it the last time.
class Workspace {
  const Workspace({required this.user, this.records = const {}});

  final SessionUser user;

  /// The server only includes what the user is allowed to read.
  final Map<RecordCollection, List<DataRecord>> records;

  List<DataRecord> of(RecordCollection collection) =>
      records[collection] ?? const [];
}
