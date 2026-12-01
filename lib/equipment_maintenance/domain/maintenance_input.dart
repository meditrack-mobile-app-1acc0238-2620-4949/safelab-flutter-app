/// A maintenance to schedule.
class NewMaintenance {
  const NewMaintenance({
    required this.type,
    required this.notes,
    required this.date,
    required this.equipmentId,
    required this.responsible,
    required this.facilityId,
  });

  final String type;
  final String notes;

  /// As `YYYY-MM-DD`.
  final String date;
  final String equipmentId;
  final String responsible;
  final String facilityId;
}

/// New values of a maintenance record.
class MaintenanceChanges {
  const MaintenanceChanges({
    required this.status,
    required this.notes,
    required this.responsible,
  });

  final String status;
  final String notes;
  final String responsible;
}

/// The day of [moment] as the API writes it.
String isoDate(DateTime moment) =>
    '${moment.year.toString().padLeft(4, '0')}-'
    '${moment.month.toString().padLeft(2, '0')}-'
    '${moment.day.toString().padLeft(2, '0')}';
