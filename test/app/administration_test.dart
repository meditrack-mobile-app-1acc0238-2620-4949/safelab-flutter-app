import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import '../support/app_robot.dart';
import '../support/change_app.dart';
import '../support/test_data.dart';

const _tick = Duration(seconds: 15);

void main() {
  final savePermissions = find.byKey(const Key('savePermissions'));
  final configure = find.byKey(const Key('permission-sensors.configure'));
  final leave = find.text('Leave without saving?');

  Future<ChangeApp> openSection(WidgetTester tester, String section) async {
    final app = await ChangeApp.start(tester);
    app.gateway.records = {
      ...app.gateway.records,
      RecordCollection.users: [
        record('emp-1', {
          'organizationId': 'org-1',
          'fullName': 'Carlos Mendoza',
          'email': 'carlos@example.test',
          'role': 'maintenanceOperator',
          'status': 'active',
          'facilityIds': ['fac-1'],
          'resourceIds': ['a2'],
        }),
      ],
      RecordCollection.invitations: [
        record('inv-1', {
          'email': 'new@example.test',
          'role': 'labTechnician',
          'code': 'CODE1',
          'status': 'pending',
        }),
      ],
      RecordCollection.subscriptions: [
        record('sub-1', {
          'plan': 'SafeLab Business',
          'status': 'active',
          'monthlyCost': 118,
          'includedSeats': 10,
          'additionalSeats': 0,
        }),
      ],
      RecordCollection.invoices: [
        record('invoice-1', {
          'number': 'SL-202612',
          'amount': 118,
          'dueDate': '2026-12-06',
          'status': 'upcoming',
        }),
      ],
    };
    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text(section));
    return app;
  }

  Future<ChangeApp> openEditor(WidgetTester tester) async {
    final app = await openSection(tester, 'Users & permissions');
    // The editor is long: taller, so that all of it is built.
    tester.view.physicalSize = const Size(480, 4200);
    await tapAndSettle(tester, find.text('Carlos Mendoza'));
    return app;
  }

  Switch switchOf(WidgetTester tester, Finder tile) =>
      tester.widget(find.descendant(of: tile, matching: find.byType(Switch)));

  testWidgets('invites an employee and shows the code', (tester) async {
    final app = await openSection(tester, 'Users & permissions');
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Invitations'));
    final email = find.byKey(const Key('inviteEmail'));
    final invite = find.byKey(const Key('createInvitation'));

    await tester.enterText(email, 'not an email');
    await tapAndSettle(tester, invite);
    expect(find.text('Invalid email.'), findsOneWidget);
    expect(app.api.requests, isEmpty);

    await tester.enterText(email, 'other@example.test');
    // The draft survives the updates and the other lists.
    await tester.pump(_tick);
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Employees'));
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Invitations'));
    app.api.answer = const {'code': 'NEWCODE'};
    await tapAndSettle(tester, invite);

    expect(app.api.requests, [
      'POST /identityaccess/organizations/org-1/invitations '
          '{"email":"other@example.test","role":"bioclinicalCoordinator",'
          '"facilityIds":["fac-1"],"resourceIds":[]}',
    ]);
    expect(find.text('Invitation created. Code: NEWCODE'), findsOneWidget);
    expect(typed(tester, email), isEmpty);
  });

  testWidgets('explains why an invitation cannot be cancelled', (tester) async {
    final app = await openSection(tester, 'Users & permissions');
    await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Invitations'));
    app.api.error = const ApiHttpException(
      status: 409,
      message: 'Only pending invitations can be cancelled.',
    );
    final loads = app.gateway.loads;

    await tapAndSettle(tester, find.widgetWithText(TextButton, 'Cancel'));

    expect(
      find.text('Only pending invitations can be cancelled.'),
      findsOneWidget,
    );
    expect(app.gateway.loads, greaterThan(loads));
    expect(
      app.api.requests.single,
      'POST /identityaccess/organizations/org-1/invitations/inv-1/cancel {}',
    );
  });

  testWidgets('saves the whole set of permissions', (tester) async {
    final app = await openEditor(tester);
    expect(tester.widget<FilledButton>(savePermissions).onPressed, isNull);
    // This role cannot be given the control of the invitations.
    expect(
      switchOf(
        tester,
        find.byKey(const Key('permission-users.invite')),
      ).onChanged,
      isNull,
    );

    // Going back to the saved value leaves nothing to save.
    await tapAndSettle(tester, configure);
    expect(find.text('Unsaved changes'), findsOneWidget);
    await tapAndSettle(tester, configure);
    await tester.pump(_tick);
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsNothing);
    await tapAndSettle(
      tester,
      find.byKey(const Key('permission-actuation.execute')),
    );
    await tester.pump(_tick);
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsOneWidget);
    await tapAndSettle(tester, savePermissions);

    expect(
      app.api.requests.single,
      startsWith(
        'PUT /identityaccess/organizations/org-1/users/emp-1/permissions '
        '{"permissions":["assets.view",',
      ),
    );
    expect(app.api.requests.single, contains('"actuation.execute"'));
    expect(find.text('Changes saved'), findsOneWidget);
    expect(find.text('Unsaved changes'), findsNothing);
  });

  testWidgets('saves the assigned equipment and sensors', (tester) async {
    final app = await openEditor(tester);
    await tapAndSettle(tester, find.text('Assigned equipment and sensors'));

    await tapAndSettle(tester, find.byKey(const Key('resource-a1')));
    await tapAndSettle(tester, find.byKey(const Key('saveAssignments')));

    expect(app.api.requests, [
      'PATCH /identityaccess/organizations/org-1/users/emp-1/assignments '
          '{"facilityIds":["fac-1"],"resourceIds":["a1","a2"]}',
    ]);
  });

  testWidgets('asks before losing unsaved permissions', (tester) async {
    final app = await openEditor(tester);
    await tapAndSettle(tester, configure);
    expect(switchOf(tester, configure).value, isTrue);

    // The back button, the way back and the other tabs ask first.
    for (final go in <Future<void> Function()>[
      () async {
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      },
      () => tapAndSettle(tester, find.text('Back to employees')),
      () => openTab(tester, 'Home'),
    ]) {
      await go();
      expect(leave, findsOneWidget);
      await tapAndSettle(tester, find.text('Keep editing'));
      expect(find.text('Unsaved changes'), findsOneWidget);
    }

    // The profile covers the editor without losing anything.
    await tapAndSettle(tester, find.byTooltip('Open my profile'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Unsaved changes'), findsOneWidget);

    await openTab(tester, 'Home');
    await tapAndSettle(tester, find.byKey(const Key('confirmDiscard')));
    expect(shownTitle(tester), 'Home');
    expect(app.api.requests, isEmpty);
  });

  testWidgets('leaves the editor with the back button', (tester) async {
    await openEditor(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(leave, findsNothing);
    expect(shownTitle(tester), 'Users & permissions');
    expect(find.text('Employees in your organization'), findsOneWidget);
  });

  testWidgets('shows the plan, the seats and a receipt', (tester) async {
    await openSection(tester, 'Subscription & billing');

    expect(find.text('SafeLab Business'), findsOneWidget);
    expect(find.text('PEN 118 / month'), findsOneWidget);
    expect(find.text('2 / 10'), findsOneWidget);
    await tapAndSettle(tester, find.text('SL-202612'));
    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('fits a narrow phone with text at 200 %', (tester) async {
    await openEditor(tester);
    tester.view.physicalSize = const Size(360, 740);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
