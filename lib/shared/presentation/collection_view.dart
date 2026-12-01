import '../domain/data_record.dart';
import '../domain/workspace.dart';
import 'error_messages.dart';

/// How the records of a collection are listed. Each bounded context declares the
/// views of its own records.
class CollectionView {
  const CollectionView({
    required this.collection,
    required this.titleEn,
    required this.titleEs,
    required this.subtitle,
    this.title = nameTitle,
    this.describe,
    this.csvColumns,
    this.filtersByStatus = true,
  });

  final RecordCollection collection;

  /// Name of the list.
  final String titleEn;
  final String titleEs;

  /// First and second line of a record.
  final String Function(DataRecord record) title;
  final String Function(DataRecord record) subtitle;

  /// Second line that needs the language of the app, used instead of
  /// [subtitle].
  final String Function(DataRecord record, Translate t)? describe;

  /// Columns of the CSV. `null` takes them from the first record.
  final List<String>? csvColumns;

  final bool filtersByStatus;

  String describeRecord(DataRecord record, Translate t) =>
      describe?.call(record, t) ?? subtitle(record);
}

/// Name, title, code or identifier of a record, as the Android app picks it.
String nameTitle(DataRecord record) {
  for (final key in ['name', 'title']) {
    if (record.text(key).trim().isNotEmpty) return record.text(key);
  }
  return record.has('code') ? record.text('code') : record.id;
}

/// For records without a name.
String idTitle(DataRecord record) => record.id;

/// Code of a record, or the facility it belongs to.
String codeOrFacility(DataRecord record) =>
    record.has('code') ? record.text('code') : record.text('facilityId');

/// Two fields on one line.
String joinFields(DataRecord record, String first, String second) =>
    '${record.text(first)} · ${record.text(second)}';
