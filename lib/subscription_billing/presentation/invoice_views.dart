import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const invoicesView = CollectionView(
  collection: RecordCollection.invoices,
  titleEn: 'Invoices and receipts',
  titleEs: 'Facturas y recibos',
  title: _invoiceNumber,
  subtitle: _invoiceSubtitle,
  // As in Android: its own columns and no filter by status.
  csvColumns: ['number', 'amount', 'status', 'dueDate'],
  filtersByStatus: false,
);

String _invoiceNumber(DataRecord record) =>
    record.has('number') ? record.text('number') : record.id;

String _invoiceSubtitle(DataRecord record) =>
    'PEN ${record.text('amount')} · ${record.text('dueDate')}';
