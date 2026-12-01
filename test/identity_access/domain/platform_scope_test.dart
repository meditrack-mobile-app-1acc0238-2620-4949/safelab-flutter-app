import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/alerts_incidents/domain/alert_actions.dart';
import 'package:safelab_flutter_app/identity_access/domain/permission_catalog.dart';
import 'package:safelab_flutter_app/identity_access/domain/platform_scope.dart';
import 'package:safelab_flutter_app/identity_access/infrastructure/bootstrap_reader.dart';
import 'package:safelab_flutter_app/sensor_monitoring/domain/sensor_input.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import '../../support/test_data.dart';
import '../../support/test_users.dart';

Map<String, Object?> _bootstrap(Map<String, Object?> user) => {
  'currentUser': user,
  'organizations': [
    {'id': 'org-1', 'name': 'First Lab'},
    {'id': 'org-2', 'name': 'Second Lab'},
  ],
  'users': [
    {'id': 'm', 'organizationId': 'org-1', 'role': 'organizationAdmin'},
    {'id': 'e1', 'organizationId': 'org-1', 'role': 'labTechnician'},
    {'id': 'e2', 'organizationId': 'org-2', 'role': 'labTechnician'},
    {'id': 'p', 'organizationId': null, 'role': 'platformAdmin'},
  ],
  'subscriptions': [
    {
      'id': 's1',
      'organizationId': 'org-1',
      'status': 'active',
      'invoices': [
        {'id': 'r1', 'status': 'upcoming'},
        {'id': 'r2', 'status': 'paid'},
      ],
    },
    {
      'id': 's2',
      'organizationId': 'org-2',
      'status': 'suspended',
      'invoices': [
        {'id': 'r3', 'status': 'upcoming'},
      ],
    },
  ],
  'alerts': [
    {'id': 'a1', 'organizationId': 'org-1', 'status': 'active'},
    {'id': 'a2', 'organizationId': 'org-2', 'status': 'acknowledged'},
    {'id': 'a3', 'organizationId': 'org-2', 'status': 'resolved'},
  ],
};

void main() {
  final platform = readWorkspace(
    _bootstrap({'id': 'p', 'role': 'platformAdmin'}),
  );

  test('counts the whole platform', () {
    final summary = PlatformSummary.of(platform);

    expect(
      (
        summary.companies,
        summary.activePlans,
        summary.users,
        summary.openAlerts,
        summary.upcomingReceipts,
      ),
      (2, 1, 4, 2, 2),
    );
  });

  test('a company has its own records, employees and receipts', () {
    final company = companyWorkspace(platform, 'org-1');
    List<String> ids(RecordCollection collection) => [
      for (final item in company.of(collection)) item.id,
    ];

    expect(ids(RecordCollection.organizations), ['org-1']);
    expect(ids(RecordCollection.users), ['e1']);
    expect(ids(RecordCollection.alerts), ['a1']);
    expect(ids(RecordCollection.subscriptions), ['s1']);
    expect(ids(RecordCollection.invoices), ['r1', 'r2']);
  });

  test('other people only receive their own company', () {
    final employee = readWorkspace(
      _bootstrap({
        'id': 'e1',
        'role': 'labTechnician',
        'organizationId': 'org-1',
      }),
    );

    expect(employee.of(RecordCollection.organizations).single.id, 'org-1');
    expect(employee.of(RecordCollection.invoices), hasLength(2));
  });

  test('the platform administrator is not offered to escalate', () {
    final active = alert('1', 'active');

    expect(
      alertActions(
        active,
        testUser(role: 'platformAdmin', permissions: allPermissions.toSet()),
      ),
      [AlertAction.acknowledge, AlertAction.resolve],
    );
    expect(
      alertActions(active, testUser(permissions: allPermissions.toSet())),
      contains(AlertAction.escalate),
    );
  });

  test('a reading within the limits, also without their decimals', () {
    expect(isWithinLimits(5, 2, 8), isTrue);
    expect(isWithinLimits(1.9, 2, 8), isFalse);
    expect(isWithinLimits(8.2, 2, 8.5), isFalse);
    expect(isWithinLimits(2.2, 2.5, 8), isFalse);
    expect(isWithinLimits(-2.2, -2.5, 8), isFalse);
  });
}
