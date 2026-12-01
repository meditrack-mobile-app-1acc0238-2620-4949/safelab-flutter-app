import 'package:flutter/widgets.dart';

import '../equipment_maintenance/presentation/maintenance_editor.dart';
import '../facility_assets/presentation/asset_editor.dart';
import '../remote_actuation/domain/remote_command.dart';
import '../remote_actuation/presentation/remote_command_dialog.dart';
import '../sensor_monitoring/presentation/sensor_editor.dart';
import '../shared/domain/data_record.dart';
import '../shared/domain/session_user.dart';
import '../shared/domain/workspace.dart';
import '../shared/presentation/collection_view.dart';
import '../shared/presentation/delete_record_dialog.dart';
import '../shared/presentation/record_action.dart';
import 'app_state.dart';
import 'services.dart';

enum DialogKind { command, edit, delete }

/// A dialog of the shell about one record.
typedef ShellDialog = ({
  DialogKind kind,
  RecordCollection collection,
  String id,
});

/// The permission to edit or delete the records of [collection].
String? _managePermission(RecordCollection collection) => switch (collection) {
  RecordCollection.assets => Permissions.assetsManage,
  RecordCollection.sensors => Permissions.sensorsConfigure,
  RecordCollection.maintenanceRecords => Permissions.maintenanceManage,
  _ => null,
};

/// The dialog for [target] over the latest data, or `null` if the record is gone
/// or the user may no longer do it.
Widget? buildShellDialog(
  ShellDialog target, {
  required SafeLabState state,
  required Workspace workspace,
  required SafeLabServices services,
  required SubmitChange onSubmit,
  required VoidCallback onClose,
}) {
  final record = workspace
      .of(target.collection)
      .where((record) => record.id == target.id)
      .firstOrNull;
  if (record == null) return null;
  final user = workspace.user;
  final online = !workspace.isOffline;
  final manage = _managePermission(target.collection);
  final allowed = manage != null && user.can(manage);

  /// Closes the dialog and sends; a failure is explained above the screen.
  void sendAndClose(Future<void> Function() send) {
    onClose();
    onSubmit(send);
  }

  switch (target.kind) {
    case DialogKind.command:
      if (!online ||
          !user.can(Permissions.actuationExecute) ||
          !acceptsCommands(record)) {
        return null;
      }
      return RemoteCommandDialog(
        state: state,
        actuator: record,
        onConfirm: (command) =>
            sendAndClose(() => services.remote.send(record.id, command)),
        onCancel: onClose,
      );
    case DialogKind.delete:
      final delete = _deletion(target.collection, record, services);
      if (!online || !allowed || delete == null) return null;
      return DeleteRecordDialog(
        state: state,
        recordTitle: nameTitle(record),
        onConfirm: () => sendAndClose(delete),
        onCancel: onClose,
      );
    case DialogKind.edit:
      // It stays open without connection, to keep what was typed.
      if (!allowed) return null;
      final save = online ? onSubmit : null;
      return switch (target.collection) {
        RecordCollection.assets => AssetEditor(
          state: state,
          workspace: workspace,
          record: record,
          gateway: services.assets,
          onSave: save,
          onClose: onClose,
        ),
        RecordCollection.sensors => SensorEditor(
          state: state,
          onlyWithinLimits: user.isPlatformAdmin,
          record: record,
          gateway: services.sensors,
          onSave: save,
          onClose: onClose,
        ),
        _ => MaintenanceEditor(
          state: state,
          record: record,
          gateway: services.maintenance,
          onSave: save,
          onClose: onClose,
        ),
      };
  }
}

/// Only equipment and sensors can be deleted.
Future<void> Function()? _deletion(
  RecordCollection collection,
  DataRecord record,
  SafeLabServices services,
) => switch (collection) {
  RecordCollection.assets => () => services.assets.delete(record.id),
  RecordCollection.sensors => () => services.sensors.delete(record.id),
  _ => null,
};
