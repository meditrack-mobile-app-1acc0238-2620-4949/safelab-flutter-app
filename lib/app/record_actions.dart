import '../alerts_incidents/presentation/alert_record_actions.dart';
import '../environmental_compliance/presentation/rule_record_actions.dart';
import '../shared/domain/data_record.dart';
import '../shared/domain/session_user.dart';
import '../shared/domain/workspace.dart';
import '../shared/presentation/record_action.dart';
import 'services.dart';
import 'shell_dialogs.dart';

/// The changes [user] may make to a record of [collection].
List<RecordAction> recordActions(
  RecordCollection collection,
  DataRecord record,
  SessionUser user,
  SafeLabServices services, {
  required void Function(DialogKind kind) open,
}) {
  OpenAction action(DialogKind kind, String en, String es) =>
      OpenAction(labelEn: en, labelEs: es, open: () => open(kind));
  final delete = action(DialogKind.delete, 'Delete', 'Eliminar');
  return switch (collection) {
    RecordCollection.alerts => alertRecordActions(
      record,
      user,
      services.alerts,
    ),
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
    RecordCollection.assets when user.can(Permissions.assetsManage) => [
      action(DialogKind.edit, 'Edit', 'Editar'),
      delete,
    ],
    RecordCollection.sensors when user.can(Permissions.sensorsConfigure) => [
      action(DialogKind.edit, 'Configure / reading', 'Configurar / lectura'),
      delete,
    ],
    RecordCollection.maintenanceRecords
        when user.can(Permissions.maintenanceManage) =>
      [action(DialogKind.edit, 'Edit maintenance', 'Editar mantenimiento')],
    _ => const [],
  };
}
