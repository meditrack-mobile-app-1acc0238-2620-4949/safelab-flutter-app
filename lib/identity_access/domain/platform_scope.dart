import '../../alerts_incidents/domain/alert_rules.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../subscription_billing/domain/receipts.dart';
import 'organization_staff.dart';

/// Counts of the whole platform, for its administrator.
class PlatformSummary {
  const PlatformSummary({
    required this.companies,
    required this.activePlans,
    required this.users,
    required this.sensors,
    required this.openAlerts,
    required this.upcomingReceipts,
  });

  factory PlatformSummary.of(Workspace workspace) {
    int count(
      RecordCollection collection, [
      bool Function(DataRecord record)? matching,
    ]) {
      final records = workspace.of(collection);
      return matching == null ? records.length : records.where(matching).length;
    }

    return PlatformSummary(
      companies: count(RecordCollection.organizations),
      activePlans: count(
        RecordCollection.subscriptions,
        (subscription) => subscription.status == 'active',
      ),
      users: count(RecordCollection.users),
      sensors: count(RecordCollection.sensors),
      openAlerts: count(RecordCollection.alerts, requiresAttention),
      upcomingReceipts: count(
        RecordCollection.invoices,
        (invoice) => invoice.status == 'upcoming',
      ),
    );
  }

  final int companies;
  final int activePlans;
  final int users;
  final int sensors;
  final int openAlerts;
  final int upcomingReceipts;
}

/// The part of [workspace] that belongs to one company. Its users are the
/// employees, without the general manager.
Workspace companyWorkspace(Workspace workspace, String organizationId) {
  List<DataRecord> own(RecordCollection collection) => [
    for (final record in workspace.of(collection))
      if (record.text('organizationId') == organizationId) record,
  ];

  return Workspace(
    user: workspace.user,
    offlineSince: workspace.offlineSince,
    records: {
      for (final collection in RecordCollection.values)
        collection: own(collection),
      RecordCollection.organizations: [
        for (final company in workspace.of(RecordCollection.organizations))
          if (company.id == organizationId) company,
      ],
      RecordCollection.users: employeesOf(
        workspace.of(RecordCollection.users),
        organizationId,
      ),
      // Receipts do not name their company; their subscription does.
      RecordCollection.invoices: receiptsOf(
        own(RecordCollection.subscriptions),
      ),
    },
  );
}
