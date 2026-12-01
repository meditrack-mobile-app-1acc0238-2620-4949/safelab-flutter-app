import 'dart:convert';

import 'data_record.dart';

/// As many columns as the Android app exports.
const _maxColumns = 12;

/// A sign that starts a formula, also in its full-width form, even behind blank,
/// control or invisible characters.
final _formulaStart = RegExp(
  r'^[\s\p{Cc}\p{Cf}\p{Z}]*[=+@＝＋－＠-]',
  unicode: true,
);

final _startsWithControl = RegExp(r'^\p{Cc}', unicode: true);

/// A number written as text, which a spreadsheet reads as that number.
final _plainNumber = RegExp(r'^[+-]?(\d+(\.\d+)?|\.\d+)([eE][+-]?\d+)?$');

/// Where a spreadsheet may begin another cell when the text is pasted into it.
final _cellBreak = RegExp(r'[\t\r\n]');

/// CSV of the [shown] records, laid out as the Android app does it: the columns
/// are the first fields of the first record of [all], every value is quoted and
/// there is no line break at the end.
///
/// Unlike Android, [privateFields] are left out and texts that a spreadsheet
/// could run as a formula are marked as text.
String recordsCsv({
  required List<DataRecord> all,
  required List<DataRecord> shown,
}) {
  final columns = all.isEmpty
      ? const ['id']
      : all.first.fields.keys
            .where((key) => !privateFields.contains(key))
            .take(_maxColumns)
            .toList();
  final header = _line(columns.map(_asText));
  final rows = shown.map(
    (record) => _line([
      for (final column in columns)
        // A record without the field leaves it empty.
        record.fields.containsKey(column) ? _text(record.fields[column]) : '',
    ]),
  );
  return '$header\n${rows.join('\n')}';
}

String _line(Iterable<String> values) =>
    values.map((value) => '"${value.replaceAll('"', '""')}"').join(',');

/// Lists and objects are written as JSON; numbers, booleans and `null` as they
/// are, like Android.
String _text(Object? value) => switch (value) {
  String() => _asText(value),
  Map() || List() => jsonEncode(_withoutPrivateFields(value)),
  _ => '$value',
};

/// Puts an apostrophe, which spreadsheets read as "this is text", before what
/// could run as a formula in [value]. A plain number stays as it is.
String _asText(String value) {
  if (_plainNumber.hasMatch(value)) return value;
  final marked = value.splitMapJoin(
    _cellBreak,
    onNonMatch: (part) =>
        _formulaStart.hasMatch(part) && !_plainNumber.hasMatch(part)
        ? "'$part"
        : part,
  );
  // The whole text may also be read as one cell. A control character at its
  // start is unsafe on its own.
  final unsafeStart =
      _formulaStart.hasMatch(value) || _startsWithControl.hasMatch(value);
  return unsafeStart && !marked.startsWith("'") ? "'$marked" : marked;
}

Object? _withoutPrivateFields(Object? value) => switch (value) {
  Map() => {
    for (final MapEntry(:key, :value) in value.entries)
      if (!privateFields.contains(key)) key: _withoutPrivateFields(value),
  },
  List() => value.map(_withoutPrivateFields).toList(),
  _ => value,
};
