import '../domain/data_record.dart';
import '../domain/workspace.dart';

/// The only collections kept on the device.
const cachedCollections = [
  RecordCollection.sensors,
  RecordCollection.assets,
  RecordCollection.alerts,
];

/// A copy of the records of one user, as they were at [syncedAt].
class CachedCopy {
  const CachedCopy({required this.syncedAt, required this.records});

  final DateTime syncedAt;
  final Map<RecordCollection, List<DataRecord>> records;
}

/// Port to the copy kept on the device. It holds one user at a time.
abstract interface class OfflineCache {
  /// Replaces everything stored with the records of [userId].
  Future<void> replace(String userId, CachedCopy copy);

  /// `null` if nothing is stored for [userId].
  Future<CachedCopy?> read(String userId);

  Future<void> clear();
}
