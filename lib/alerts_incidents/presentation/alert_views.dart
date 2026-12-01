import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const alertsView = CollectionView(
  collection: RecordCollection.alerts,
  titleEn: 'Alerts',
  titleEs: 'Alertas',
  subtitle: _messageOrDescription,
);

const incidentsView = CollectionView(
  collection: RecordCollection.incidents,
  titleEn: 'Incidents',
  titleEs: 'Incidentes',
  subtitle: _messageOrDescription,
);

String _messageOrDescription(DataRecord record) =>
    record.has('message') ? record.text('message') : record.text('description');
