import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/app/destinations.dart';

import '../support/test_users.dart';

void main() {
  const full = 'home sensors alerts equipment more';
  const basic = 'home sensors alerts more';

  // Role: (tabs, sections of More), with the default permissions.
  const expected = {
    'organizationAdmin': (
      full,
      'facilities compliance remote reports audit users billing',
    ),
    'bioclinicalCoordinator': (full, 'facilities compliance reports'),
    'pharmaOperationsCoordinator': (full, 'facilities compliance reports'),
    'labTechnician': (basic, 'facilities'),
    'pharmaTechnician': (basic, 'facilities'),
    'complianceOfficer': (full, 'facilities compliance reports audit'),
    'maintenanceOperator': (full, 'facilities remote'),
  };

  expected.forEach((role, destinations) {
    test('$role sees its tabs and sections', () {
      final user = testUser(role: role);
      final (tabs, sections) = destinations;

      expect(tabsFor(user).map((tab) => tab.name).join(' '), tabs);
      expect(sectionsFor(user).map((s) => s.name).join(' '), sections);
    });
  });

  test('permissions, not the role, decide what is shown', () {
    final granted = testUser(
      role: 'labTechnician',
      permissions: {'maintenance.view', 'audit.view'},
    );

    expect(tabsFor(granted), [MainTab.equipment, MainTab.more]);
    expect(sectionsFor(granted), [MoreSection.audit]);
  });

  test('only the general manager sees users and billing', () {
    final employee = testUser(
      role: 'complianceOfficer',
      permissions: {'users.view', 'billing.read'},
    );

    expect(sectionsFor(employee), isEmpty);
    expect(sectionsFor(testUser(permissions: {})), [
      MoreSection.users,
      MoreSection.billing,
    ]);
  });
}
