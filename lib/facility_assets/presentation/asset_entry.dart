import '../../shared/domain/input_problem.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/entry_option.dart';
import '../../shared/presentation/prepared_change.dart';
import '../application/assets_gateway.dart';
import '../domain/asset_input.dart';

/// Form to register equipment. The general manager chooses who is responsible;
/// other people become responsible for what they register.
EntryOption? assetEntry(Workspace workspace, AssetsGateway gateway) {
  final user = workspace.user;
  if (!user.can(Permissions.assetsManage)) return null;
  final facility = user.firstFacility;
  final candidates = user.isManager
      ? responsibleCandidates(workspace.of(RecordCollection.users), facility)
      : null;
  return EntryOption(
    titleEn: 'Add equipment',
    titleEs: 'Agregar equipo',
    assignees: candidates,
    prepare: (name, note, assigneeId) {
      if (name.isEmpty || facility.isEmpty) {
        return const InvalidInput(InputProblem.missingNameOrFacility);
      }
      if (!isValidAssetName(name)) {
        return const InvalidInput(InputProblem.assetNameLength);
      }
      if (candidates != null &&
          assigneeId != null &&
          !candidates.any((employee) => employee.id == assigneeId)) {
        return const InvalidInput(InputProblem.responsibleNotAllowed);
      }
      final asset = NewAsset(
        name: name,
        facilityId: facility,
        location: note,
        responsible: user.isManager ? '' : user.fullName,
        responsibleUserId: user.isManager ? assigneeId : user.id,
      );
      return ReadyChange(() => gateway.create(asset));
    },
  );
}
