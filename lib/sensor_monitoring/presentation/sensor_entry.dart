import '../../shared/domain/input_problem.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/entry_option.dart';
import '../../shared/presentation/prepared_change.dart';
import '../application/sensors_gateway.dart';
import '../domain/sensor_input.dart';

/// Form to register a sensor. As in Android, it is linked to the first piece of
/// equipment the person can see, and the description is not sent.
EntryOption? sensorEntry(Workspace workspace, SensorsGateway gateway) {
  final user = workspace.user;
  if (!user.can(Permissions.sensorsConfigure)) return null;
  final equipment = workspace.of(RecordCollection.assets).firstOrNull;
  return EntryOption(
    titleEn: 'Add sensor',
    titleEs: 'Agregar sensor',
    prepare: (name, note, _) {
      if (name.isEmpty || user.firstFacility.isEmpty) {
        return const InvalidInput(InputProblem.missingNameOrFacility);
      }
      if (equipment == null) {
        return const InvalidInput(InputProblem.equipmentRequired);
      }
      return ReadyChange(
        () => gateway.create(
          NewSensor(
            name: name,
            code: newSensorCode(),
            facilityId: equipment.text('facilityId'),
            assetId: equipment.id,
          ),
        ),
      );
    },
  );
}
