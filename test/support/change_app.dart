import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import 'app_robot.dart';
import 'fake_api_client.dart';
import 'fake_identity_gateway.dart';
import 'test_data.dart';
import 'test_users.dart';

/// A signed-in app to try changes on, with a facility, employees, equipment
/// and sensors.
class ChangeApp {
  ChangeApp._(this.gateway, this.api);

  final FakeIdentityGateway gateway;
  final FakeApiClient api;

  static Future<ChangeApp> start(
    WidgetTester tester, {
    String role = 'organizationAdmin',
    Set<String> extra = const {},
    bool withEquipment = true,
  }) async {
    final gateway = FakeIdentityGateway(
      user: testUser(
        role: role,
        permissions: {...defaultPermissions[role]!, ...extra},
      ),
      records: {
        ...testRecords(),
        if (!withEquipment) RecordCollection.assets: const [],
        RecordCollection.facilities: [
          record('fac-1', {'name': 'Central Lab'}),
        ],
        RecordCollection.users: [
          record('emp-1', {
            'fullName': 'Carlos Mendoza',
            'role': 'labTechnician',
            'status': 'active',
          }),
        ],
      },
    );
    final api = FakeApiClient();
    await launchApp(tester, gateway: gateway, api: api);
    await signIn(tester);
    return ChangeApp._(gateway, api);
  }
}

/// Opens "Facilities & assets" on its list of assets.
Future<void> openAssets(WidgetTester tester) async {
  await openTab(tester, 'More');
  await tapAndSettle(tester, find.text('Facilities & assets'));
  await tapAndSettle(tester, find.widgetWithText(OutlinedButton, 'Assets'));
}

/// Chooses an action in the menu of a record.
Future<void> chooseAction(
  WidgetTester tester,
  String record,
  String action,
) async {
  await tapAndSettle(tester, find.byTooltip('Actions for $record'));
  await tapAndSettle(tester, find.text(action).last);
}

Finder field(String label) => find.widgetWithText(TextField, label);

String typed(WidgetTester tester, Finder finder) =>
    tester.widget<TextField>(finder).controller!.text;
