import '../alerts_incidents/presentation/alert_record_actions.dart';
import '../environmental_compliance/presentation/rule_record_actions.dart';
import '../shared/domain/data_record.dart';
import '../shared/domain/session_user.dart';
import '../shared/domain/workspace.dart';
import '../shared/presentation/record_action.dart';
import 'services.dart';

/// The changes [user] may make to a record of [collection].
List<RecordAction> recordActions(
  RecordCollection collection,
  DataRecord record,
  SessionUser user,
  SafeLabServices services,
) => switch (collection) {
  RecordCollection.alerts => alertRecordActions(record, user, services.alerts),
  RecordCollection.incidents => incidentRecordActions(
    record,
    user,
    services.alerts,
  ),
  RecordCollection.complianceRules => ruleRecordActions(
    record,
    user,
    services.compliance,
  ),
  _ => const [],
};
