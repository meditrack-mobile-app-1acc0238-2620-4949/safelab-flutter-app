import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const auditLogsView = CollectionView(
  collection: RecordCollection.auditLogs,
  titleEn: 'Audit trail',
  titleEs: 'Auditoría',
  title: idTitle,
  subtitle: _auditSubtitle,
);

String _auditSubtitle(DataRecord entry) => joinFields(entry, 'actor', 'action');
