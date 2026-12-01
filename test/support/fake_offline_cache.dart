import 'package:safelab_flutter_app/shared/application/offline_cache.dart';

/// [OfflineCache] kept in memory, since SQLite does not run in these tests.
class FakeOfflineCache implements OfflineCache {
  String? userId;
  CachedCopy? copy;

  /// What every operation fails with.
  Error? failure;

  @override
  Future<void> replace(String userId, CachedCopy copy) async {
    _check();
    this.userId = userId;
    this.copy = copy;
  }

  @override
  Future<CachedCopy?> read(String userId) async {
    _check();
    return userId == this.userId ? copy : null;
  }

  @override
  Future<void> clear() async {
    _check();
    userId = null;
    copy = null;
  }

  void _check() {
    if (failure != null) throw failure!;
  }
}
