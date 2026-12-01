import '../../shared/domain/data_record.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/domain/workspace.dart';
import '../../subscription_billing/domain/receipts.dart';

/// Reads the answer of `/integration/bootstrap`.
Workspace readWorkspace(Map<String, dynamic> bootstrap) {
  final current = bootstrap['currentUser'];
  if (current is! Map<String, dynamic>) {
    throw const FormatException('The bootstrap has no current user.');
  }
  final user = DataRecord(current);
  if (user.id.isEmpty || user.text('role').isEmpty) {
    throw const FormatException('The current user has no id or role.');
  }
  final organizationId = user.text('organizationId');
  final permissions = current['effectivePermissions'];
  final organization = _records(
    bootstrap['organizations'],
  ).where((record) => record.id == organizationId).firstOrNull;
  final sessionUser = SessionUser(
    id: user.id,
    role: user.text('role'),
    username: user.text('username'),
    email: user.text('email'),
    firstName: user.text('firstName'),
    lastName: user.text('lastName'),
    phone: user.text('phone'),
    age: user.text('age'),
    city: user.text('city'),
    jobTitle: user.text('jobTitle'),
    organizationName: organization?.text('name') ?? 'SafeLab Platform',
    organizationId: organizationId,
    segment: organization?.text('segment') ?? '',
    fullName: user.has('fullName')
        ? user.text('fullName')
        : '${user.text('firstName')} ${user.text('lastName')}'.trim(),
    facilityIds: _texts(current['facilityIds']),
    permissions: Set.unmodifiable(_texts(permissions)),
  );

  // Like Android, only the records of the user's organization are shown, even
  // though the server already filters them.
  bool belongs(DataRecord record) =>
      sessionUser.isPlatformAdmin ||
      organizationId.isEmpty ||
      record.text('organizationId') == organizationId;

  final records = <RecordCollection, List<DataRecord>>{
    for (final collection in RecordCollection.values)
      collection: List.unmodifiable(
        _records(bootstrap[collection.name]).where(belongs),
      ),
  };
  // A company is not a record of itself, and the receipts come inside each
  // subscription.
  records[RecordCollection.organizations] = List.unmodifiable(
    _records(bootstrap['organizations']).where(
      (company) => sessionUser.isPlatformAdmin || company.id == organizationId,
    ),
  );
  records[RecordCollection.invoices] = List.unmodifiable(
    receiptsOf(records[RecordCollection.subscriptions]!),
  );

  return Workspace(
    user: sessionUser,
    records: records,
    permissionOverrides: _overrides(bootstrap['permissionOverrides']),
  );
}

/// For each user, the permissions marked as given.
Map<String, Set<String>> _overrides(Object? overrides) => overrides is Map
    ? Map.unmodifiable({
        for (final MapEntry(:key, :value) in overrides.entries)
          if (value is Map)
            '$key': Set<String>.unmodifiable([
              for (final MapEntry(:key, value: given) in value.entries)
                if (given == true) '$key',
            ]),
      })
    : const {};

List<String> _texts(Object? list) =>
    list is List ? List.unmodifiable(list.whereType<String>()) : const [];

Iterable<DataRecord> _records(Object? list) => list is List
    ? list.whereType<Map<String, dynamic>>().map(DataRecord.new)
    : const [];
