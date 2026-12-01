import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/identity_access/domain/permission_catalog.dart';
import 'package:safelab_flutter_app/shared/application/preferences_store.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';

import '../support/app_robot.dart';
import '../support/fake_identity_gateway.dart';
import '../support/fake_preferences_store.dart';
import '../support/test_data.dart';
import '../support/test_users.dart';

/// The guidelines of `flutter_test`: touch targets of at least 48, a label on
/// everything that can be tapped and text with enough contrast.
Future<void> _check(WidgetTester tester, String screen) async {
  for (final guideline in [
    androidTapTargetGuideline,
    labeledTapTargetGuideline,
    textContrastGuideline,
  ]) {
    await expectLater(tester, meetsGuideline(guideline), reason: screen);
  }
}

void main() {
  FakeIdentityGateway gateway(String role) {
    final records = testRecords();
    return FakeIdentityGateway(
      user: testUser(
        role: role,
        permissions: role == 'platformAdmin'
            ? allPermissions.toSet()
            : {
                ...defaultPermissions[role]!,
                'sensors.configure',
                'actuation.execute',
              },
      ),
      records: {
        ...records,
        RecordCollection.organizations: [
          record('org-1', {
            'name': 'Test Laboratory',
            'city': 'Lima',
            'status': 'active',
          }),
        ],
        RecordCollection.users: [
          record('emp-1', {
            'organizationId': 'org-1',
            'fullName': 'Carlos Mendoza',
            'email': 'carlos@example.test',
            'role': 'labTechnician',
            'status': 'active',
          }),
        ],
        RecordCollection.invitations: [
          record('inv-1', {
            'email': 'new@example.test',
            'code': 'CODE1',
            'status': 'pending',
          }),
        ],
        RecordCollection.subscriptions: [
          record('sub-1', {
            'organizationId': 'org-1',
            'plan': 'SafeLab Business',
            'status': 'active',
            'monthlyCost': 118,
            'includedSeats': 10,
          }),
        ],
        RecordCollection.invoices: [
          record('r1', {'number': 'SL-1', 'amount': 118, 'status': 'paid'}),
        ],
        RecordCollection.actuators: [
          record('ac1', {'name': 'Cooling unit', 'status': 'ready'}),
        ],
      },
    );
  }

  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';

    Future<void> start(WidgetTester tester, [String? role]) async {
      await launchApp(
        tester,
        gateway: role == null ? null : gateway(role),
        preferences: FakePreferencesStore(
          saved: AppPreferences(darkMode: dark),
        ),
      );
      if (role != null) await signIn(tester);
    }

    Future<void> back(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    testWidgets('sign-in, registration and terms, $theme theme', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await start(tester);
      await _check(tester, 'sign in');

      await tapAndSettle(tester, find.byKey(const Key('openRegister')));
      await _check(tester, 'register a company');
      await tapAndSettle(tester, find.text('I have an invitation'));
      await _check(tester, 'register with an invitation');
      final terms = find.text('Read the Terms and Conditions');
      await tapAndSettle(tester, terms);
      await _check(tester, 'terms');
      semantics.dispose();
    });

    testWidgets('tabs, records and dialogs, $theme theme', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(tester, 'organizationAdmin');
      await _check(tester, 'home');

      for (final tab in ['Sensors', 'Alerts', 'Equipment', 'More']) {
        await openTab(tester, tab);
        await _check(tester, tab);
      }
      await openTab(tester, 'Sensors');
      await tapAndSettle(tester, find.text('Add sensor'));
      await _check(tester, 'new sensor');
      await tapAndSettle(tester, find.text('Room humidity'));
      await _check(tester, 'record detail');
      await back(tester);
      await tapAndSettle(tester, find.byTooltip('Actions for Room humidity'));
      await _check(tester, 'record menu');
      await tapAndSettle(tester, find.text('Configure / reading'));
      await _check(tester, 'sensor editor');
      semantics.dispose();
    });

    testWidgets('sections and profile, $theme theme', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(tester, 'organizationAdmin');

      for (final section in [
        'Facilities & assets',
        'Environmental compliance',
        'Remote control',
        'Reports & analytics',
        'Audit & traceability',
        'Subscription & billing',
        'Users & permissions',
      ]) {
        await openTab(tester, 'More');
        await tapAndSettle(tester, find.text(section));
        await _check(tester, section);
      }
      await tapAndSettle(
        tester,
        find.widgetWithText(ChoiceChip, 'Invitations'),
      );
      await _check(tester, 'invitations');
      await tapAndSettle(tester, find.widgetWithText(ChoiceChip, 'Employees'));
      await tapAndSettle(tester, find.text('Carlos Mendoza'));
      await _check(tester, 'access editor');
      await back(tester);
      await tapAndSettle(tester, find.byTooltip('Open my profile'));
      await _check(tester, 'profile');
      await tapAndSettle(tester, find.byKey(const Key('editProfile')));
      await _check(tester, 'profile editor');
      semantics.dispose();
    });

    testWidgets('platform console, $theme theme', (tester) async {
      final semantics = tester.ensureSemantics();
      await start(tester, 'platformAdmin');
      await _check(tester, 'overview');

      for (final tab in ['Organizations', 'Activity & audit', 'More']) {
        await openTab(tester, tab);
        await _check(tester, tab);
      }
      for (final section in ['Global users', 'Subscriptions', 'Settings']) {
        await openTab(tester, 'More');
        await tapAndSettle(tester, find.text(section));
        await _check(tester, section);
      }
      await openTab(tester, 'Organizations');
      await tapAndSettle(tester, find.text('Test Laboratory'));
      for (final part in [
        'General',
        'Users',
        'Devices',
        'Billing',
        'Operations',
      ]) {
        await tapAndSettle(tester, find.widgetWithText(ChoiceChip, part));
        await _check(tester, 'company $part');
      }
      await tapAndSettle(tester, find.byKey(const Key('viewAll-alerts')));
      await _check(tester, 'all records');
      semantics.dispose();
    });
  }

  testWidgets('every section fits a narrow phone in Spanish at 200 %', (
    tester,
  ) async {
    await launchApp(
      tester,
      gateway: gateway('organizationAdmin'),
      preferences: FakePreferencesStore(
        saved: const AppPreferences(spanish: true),
      ),
    );
    await signIn(tester);
    tester.view.physicalSize = const Size(360, 7000);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    void expectFits(String screen) =>
        expect(tester.takeException(), isNull, reason: screen);
    expectFits('Inicio');

    for (final tab in ['Sensores', 'Alertas', 'Equipos', 'Más']) {
      await openTab(tester, tab);
      expectFits(tab);
    }
    for (final section in [
      'Sedes y activos',
      'Cumplimiento ambiental',
      'Control remoto',
      'Reportes y análisis',
      'Auditoría y trazabilidad',
      'Suscripción y pagos',
      'Usuarios y permisos',
    ]) {
      await openTab(tester, 'Más');
      await tapAndSettle(tester, find.text(section));
      expectFits(section);
    }
    await tapAndSettle(tester, find.byTooltip('Abrir mi perfil'));
    expectFits('perfil');
  });
}
