import '../../shared/domain/input_problem.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/entry_option.dart';
import '../../shared/presentation/prepared_change.dart';
import '../application/reports_gateway.dart';

/// Form to register a report. As in Android, the description is not sent.
EntryOption? reportEntry(Workspace workspace, ReportsGateway gateway) {
  final user = workspace.user;
  if (!user.can(Permissions.reportsExport)) return null;
  final facility = user.firstFacility;
  return EntryOption(
    titleEn: 'Generate report',
    titleEs: 'Generar reporte',
    prepare: (name, note, _) {
      if (name.isEmpty || facility.isEmpty) {
        return const InvalidInput(InputProblem.missingNameOrFacility);
      }
      return ReadyChange(
        () => gateway.create(title: name, facilityId: facility),
      );
    },
  );
}
