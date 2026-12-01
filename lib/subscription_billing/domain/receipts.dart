import '../../shared/domain/data_record.dart';

/// The receipts the server includes inside each subscription.
List<DataRecord> receiptsOf(Iterable<DataRecord> subscriptions) => [
  for (final subscription in subscriptions)
    if (subscription.fields['invoices'] case final List<Object?> invoices)
      for (final invoice in invoices.whereType<Map<String, dynamic>>())
        DataRecord(invoice),
];
