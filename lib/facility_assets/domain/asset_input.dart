import '../../shared/domain/data_record.dart';
import '../../shared/domain/input_problem.dart';

/// Statuses the API accepts for equipment.
const assetStatuses = ['compliant', 'warning', 'critical', 'maintenance'];

/// Equipment to register.
class NewAsset {
  const NewAsset({
    required this.name,
    required this.facilityId,
    this.location = '',
    this.responsible = '',
    this.responsibleUserId,
  });

  final String name;
  final String facilityId;
  final String location;

  /// Name shown as responsible when no employee is linked.
  final String responsible;

  /// The employee responsible for it, who gets access to it.
  final String? responsibleUserId;
}

/// A linked responsible employee, or nobody.
typedef Assignment = ({String? userId});

/// New values of a piece of equipment.
class AssetChanges {
  const AssetChanges({
    required this.name,
    required this.category,
    required this.storageUnit,
    required this.location,
    required this.facilityId,
    required this.status,
    this.lastInspection = '',
    this.assignment,
  });

  final String name;
  final String category;
  final String storageUnit;
  final String location;
  final String facilityId;
  final String status;

  /// As `YYYY-MM-DD`, or empty to leave it as it is.
  final String lastInspection;

  /// `null` leaves the responsible employee as it is. Only the general manager
  /// changes it.
  final Assignment? assignment;
}

/// The limits of the API for the name.
bool isValidAssetName(String name) => name.length >= 3 && name.length <= 120;

InputProblem? checkAssetChanges(AssetChanges changes) {
  if (!isValidAssetName(changes.name) ||
      changes.category.isEmpty ||
      changes.facilityId.isEmpty) {
    return InputProblem.assetFields;
  }
  if (changes.lastInspection.isNotEmpty &&
      !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(changes.lastInspection)) {
    return InputProblem.inspectionDate;
  }
  return null;
}

/// The employees of [users] who may be responsible for equipment of a
/// facility: active, not managers, and with access to it.
List<DataRecord> responsibleCandidates(
  List<DataRecord> users,
  String facilityId,
) => [
  for (final user in users)
    if (user.status == 'active' &&
        !const {
          'organizationAdmin',
          'platformAdmin',
        }.contains(user.text('role')) &&
        _reaches(user, facilityId))
      user,
];

/// An employee without assigned facilities reaches all of them.
bool _reaches(DataRecord user, String facilityId) {
  final facilities = user.fields['facilityIds'];
  return facilities is! List ||
      facilities.isEmpty ||
      facilities.contains(facilityId);
}
