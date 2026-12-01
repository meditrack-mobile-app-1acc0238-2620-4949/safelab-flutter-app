import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../application/offline_cache.dart';
import '../../domain/data_record.dart';

/// [OfflineCache] in its own SQLite database, apart from the preferences.
class SqfliteOfflineCache implements OfflineCache {
  static const _fileName = 'safelab_cache.db';
  static const _records = 'cache_records';
  static const _meta = 'cache_meta';

  Future<Database>? _database;

  @override
  Future<void> replace(String userId, CachedCopy copy) async {
    final database = await _open();
    await database.transaction((transaction) async {
      final batch = transaction.batch()
        ..delete(_records)
        ..delete(_meta)
        ..insert(_meta, {
          'user_id': userId,
          'synced_at': copy.syncedAt.toUtc().toIso8601String(),
        });
      for (final MapEntry(key: collection, value: records)
          in copy.records.entries) {
        for (final (position, record) in records.indexed) {
          batch.insert(_records, {
            'user_id': userId,
            'collection': collection.name,
            'position': position,
            'record_id': record.id,
            'payload': jsonEncode(record.fields),
          });
        }
      }
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<CachedCopy?> read(String userId) async {
    final database = await _open();
    final meta = await database.query(
      _meta,
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    if (meta.isEmpty) return null;
    final rows = await database.query(
      _records,
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'collection, position',
    );
    return CachedCopy(
      syncedAt: DateTime.parse(meta.single['synced_at'] as String).toLocal(),
      records: {
        for (final collection in cachedCollections)
          collection: [
            for (final row in rows)
              if (row['collection'] == collection.name)
                DataRecord(
                  jsonDecode(row['payload'] as String) as Map<String, dynamic>,
                ),
          ],
      },
    );
  }

  @override
  Future<void> clear() async {
    final database = await _open();
    await database.transaction((transaction) async {
      await transaction.delete(_records);
      await transaction.delete(_meta);
    });
  }

  Future<Database> _open() async {
    try {
      return await (_database ??= _create());
    } catch (_) {
      // Allows a later call to try again.
      _database = null;
      rethrow;
    }
  }

  Future<Database> _create() async => openDatabase(
    join(await getDatabasesPath(), _fileName),
    version: 1,
    onCreate: (database, _) async {
      await database.execute(
        'CREATE TABLE $_records (user_id TEXT NOT NULL, '
        'collection TEXT NOT NULL, position INTEGER NOT NULL, '
        'record_id TEXT NOT NULL, payload TEXT NOT NULL)',
      );
      await database.execute(
        'CREATE TABLE $_meta (user_id TEXT PRIMARY KEY, '
        'synced_at TEXT NOT NULL)',
      );
    },
  );
}
