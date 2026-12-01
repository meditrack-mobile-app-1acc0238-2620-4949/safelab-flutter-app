import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const maintenanceView = CollectionView(
  collection: RecordCollection.maintenanceRecords,
  titleEn: 'Maintenance history',
  titleEs: 'Historial de mantenimiento',
  title: idTitle,
  subtitle: _maintenanceSubtitle,
);

String _maintenanceSubtitle(DataRecord record) =>
    joinFields(record, 'type', 'date');
