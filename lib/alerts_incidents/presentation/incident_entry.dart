import '../../shared/domain/input_problem.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/entry_option.dart';
import '../../shared/presentation/prepared_change.dart';
import '../application/alerts_gateway.dart';
import '../domain/new_incident.dart';

/// Form to open an incident.
EntryOption? incidentEntry(Workspace workspace, AlertsGateway gateway) {
  final user = workspace.user;
  if (!user.can(Permissions.incidentsCreate)) return null;
  final facility = user.firstFacility;
  return EntryOption(
    titleEn: 'Create incident',
    titleEs: 'Registrar incidente',
    prepare: (name, note, _) {
      if (name.isEmpty || facility.isEmpty) {
        return const InvalidInput(InputProblem.missingNameOrFacility);
      }
      if (!isValidIncidentDescription(note)) {
        return const InvalidInput(InputProblem.incidentDescriptionLength);
      }
      final incident = NewIncident(
        title: name,
        description: note,
        facilityId: facility,
      );
      return ReadyChange(() => gateway.createIncident(incident));
    },
  );
}
