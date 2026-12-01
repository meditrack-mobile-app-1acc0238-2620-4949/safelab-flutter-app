import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const reportsView = CollectionView(
  collection: RecordCollection.reports,
  titleEn: 'Reports',
  titleEs: 'Reportes',
  subtitle: _reportSubtitle,
);

String _reportSubtitle(DataRecord report) => report.text('type');
