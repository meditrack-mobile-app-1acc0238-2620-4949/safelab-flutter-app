import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const invoicesView = CollectionView(
  collection: RecordCollection.invoices,
  titleEn: 'Receipts',
  titleEs: 'Recibos',
  title: _invoiceNumber,
  subtitle: _invoiceSubtitle,
);

String _invoiceNumber(DataRecord record) =>
    record.has('number') ? record.text('number') : record.id;

String _invoiceSubtitle(DataRecord record) =>
    'PEN ${record.text('amount')} · ${record.text('dueDate')}';
