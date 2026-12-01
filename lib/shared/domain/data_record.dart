/// Fields of a record that are never shown nor exported.
const privateFields = {'password', 'token', 'resourceIds', 'facilityIds'};

/// A business record as the server sends it.
///
/// Every field is kept, in the order received, because the detail of a record
/// shows them all and the search looks into them all.
class DataRecord {
  DataRecord(Map<String, Object?> fields) : fields = Map.unmodifiable(fields);

  final Map<String, Object?> fields;

  String get id => text('id');

  bool has(String key) => fields[key] != null;

  /// The value of [key] as text, empty if it is missing.
  String text(String key) => '${fields[key] ?? ''}';

  String get status => text('status');
}
