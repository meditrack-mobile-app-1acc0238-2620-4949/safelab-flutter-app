import '../../shared/domain/input_problem.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/entry_option.dart';
import '../../shared/presentation/prepared_change.dart';
import '../application/maintenance_gateway.dart';
import '../domain/maintenance_input.dart';

/// Form to record maintenance for today. As in Android, it belongs to the first
/// piece of equipment the person can see.
EntryOption? maintenanceEntry(
  Workspace workspace,
  MaintenanceGateway gateway, {
  DateTime Function() now = DateTime.now,
}) {
  final user = workspace.user;
  if (!user.can(Permissions.maintenanceManage)) return null;
  final equipment = workspace.of(RecordCollection.assets).firstOrNull;
  return EntryOption(
    titleEn: 'Record maintenance',
    titleEs: 'Registrar mantenimiento',
    prepare: (name, note, _) {
      if (name.isEmpty || user.firstFacility.isEmpty) {
        return const InvalidInput(InputProblem.missingNameOrFacility);
      }
      if (equipment == null) {
        return const InvalidInput(InputProblem.equipmentRequired);
      }
      return ReadyChange(
        () => gateway.create(
          NewMaintenance(
            type: name,
            notes: note,
            date: isoDate(now()),
            equipmentId: equipment.id,
            responsible: user.fullName,
            facilityId: user.firstFacility,
          ),
        ),
      );
    },
  );
}
