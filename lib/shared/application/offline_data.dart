import '../domain/session_user.dart';
import '../domain/workspace.dart';
import 'api_exception.dart';
import 'offline_cache.dart';

/// Whether [error] means the server could not be reached, which is when the
/// copy on the device is shown.
bool isConnectionFailure(Object error) =>
    error is ApiNetworkException ||
    error is ApiHttpException && error.isTemporary;

/// Keeps the read-only copy used while the connection fails.
///
/// A failure of the storage never stops the app: it only goes without a copy.
class OfflineData {
  OfflineData(this._cache, {DateTime Function()? now, this.onError})
    : _now = now ?? DateTime.now;

  final OfflineCache _cache;
  final DateTime Function() _now;
  final void Function(Object error)? onError;

  /// Stores the records just received from the server.
  Future<void> remember(Workspace workspace) => _safely(
    () => _cache.replace(
      workspace.user.id,
      CachedCopy(
        syncedAt: _now(),
        records: {
          for (final collection in cachedCollections)
            collection: [
              for (final record in workspace.of(collection))
                record.withoutPrivateFields(),
            ],
        },
      ),
    ),
  );

  /// [current] with the cached collections taken from the copy, limited to what
  /// the user may still see. `null` if there is no copy of this user.
  Future<Workspace?> recall(Workspace current) async {
    CachedCopy? copy;
    await _safely(() async => copy = await _cache.read(current.user.id));
    final stored = copy;
    if (stored == null) return null;
    return current.offline(
      since: stored.syncedAt,
      records: {
        for (final collection in cachedCollections)
          collection: current.user.can(_permissionOf(collection))
              ? stored.records[collection] ?? const []
              : const [],
      },
    );
  }

  /// Removes the copy, whoever it belongs to.
  Future<void> forget() => _safely(_cache.clear);

  static String _permissionOf(RecordCollection collection) =>
      switch (collection) {
        RecordCollection.sensors => Permissions.sensorsView,
        RecordCollection.assets => Permissions.assetsView,
        _ => Permissions.incidentsView,
      };

  Future<void> _safely(Future<void> Function() action) async {
    try {
      await action();
    } on Object catch (error) {
      // Storage errors may also be `Error`s, for example without a database.
      onError?.call(error);
    }
  }
}
