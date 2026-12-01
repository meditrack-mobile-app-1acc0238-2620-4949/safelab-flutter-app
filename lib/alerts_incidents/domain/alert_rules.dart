import '../../shared/domain/data_record.dart';

/// An alert still waits for someone while it is active or only acknowledged.
bool requiresAttention(DataRecord alert) =>
    const {'active', 'acknowledged'}.contains(alert.status);

/// Whether an incident is still being worked on.
bool isOpenIncident(DataRecord incident) =>
    const {'open', 'investigating', 'in_progress'}.contains(incident.status);
