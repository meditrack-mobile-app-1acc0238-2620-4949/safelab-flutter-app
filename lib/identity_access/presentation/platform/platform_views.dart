import '../../../alerts_incidents/presentation/alert_views.dart';
import '../../../audit_traceability/presentation/audit_views.dart';
import '../../../facility_assets/presentation/facility_views.dart';
import '../../../remote_actuation/presentation/remote_views.dart';
import '../../../sensor_monitoring/presentation/sensor_views.dart';
import '../../../shared/domain/data_record.dart';
import '../../../shared/domain/workspace.dart';
import '../../../shared/presentation/collection_view.dart';
import '../../../shared/presentation/error_messages.dart';
import '../../../shared/presentation/role_names.dart';
import '../../../subscription_billing/presentation/invoice_views.dart';

/// Accounts, as the console lists them.
const platformUsersView = CollectionView(
  collection: RecordCollection.users,
  titleEn: 'Users',
  titleEs: 'Usuarios',
  title: _fullName,
  subtitle: _email,
  describe: _emailAndRole,
  // The columns of the Android app.
  csvColumns: [
    'username',
    'fullName',
    'email',
    'role',
    'organization',
    'status',
  ],
);

/// Every account, under the name of its full list.
const _globalUsersView = CollectionView(
  collection: RecordCollection.users,
  titleEn: 'Global users',
  titleEs: 'Usuarios globales',
  title: _fullName,
  subtitle: _email,
  describe: _emailAndRole,
  csvColumns: [
    'username',
    'fullName',
    'email',
    'role',
    'organization',
    'status',
  ],
);

const _auditRecordsView = CollectionView(
  collection: RecordCollection.auditLogs,
  titleEn: 'Audit records',
  titleEs: 'Registros de auditoría',
  title: idTitle,
  subtitle: _auditSubtitle,
);

/// The list that shows every record of [collection] in the console.
CollectionView platformListView(RecordCollection collection) =>
    switch (collection) {
      RecordCollection.users => _globalUsersView,
      RecordCollection.assets => equipmentView,
      RecordCollection.sensors => sensorsView,
      RecordCollection.actuators => actuatorsView,
      RecordCollection.alerts => alertsView,
      RecordCollection.incidents => incidentsView,
      RecordCollection.auditLogs => _auditRecordsView,
      RecordCollection.invoices => invoicesView,
      _ => throw ArgumentError.value(collection, 'collection'),
    };

String _fullName(DataRecord user) => user.text('fullName');

String _email(DataRecord user) => user.text('email');

String _emailAndRole(DataRecord user, Translate t) =>
    '${user.text('email')} · ${roleName(user.text('role'), t)}';

String _auditSubtitle(DataRecord entry) => auditLogsView.subtitle(entry);
