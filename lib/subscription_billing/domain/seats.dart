import '../../shared/domain/data_record.dart';

/// Employee seats of a company, counted as the Android app does. The general
/// manager uses none.
class Seats {
  const Seats({required this.used, required this.capacity});

  /// [employees] and [invitations] are those of the company.
  factory Seats.of({
    required DataRecord? subscription,
    required Iterable<DataRecord> employees,
    required Iterable<DataRecord> invitations,
  }) => Seats(
    used:
        employees.where((employee) => employee.status == 'active').length +
        invitations.where((invite) => invite.status == 'pending').length,
    capacity: subscription == null
        ? 0
        : _count(subscription, 'includedSeats', 10) +
              _count(subscription, 'additionalSeats', 0),
  );

  final int used;
  final int capacity;

  int get available => used >= capacity ? 0 : capacity - used;

  static int _count(DataRecord record, String field, int otherwise) {
    final value = record.fields[field];
    return value is num ? value.toInt() : otherwise;
  }
}
