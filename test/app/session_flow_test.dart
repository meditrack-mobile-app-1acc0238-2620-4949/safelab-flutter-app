import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';

import '../support/app_robot.dart';
import '../support/fake_identity_gateway.dart';
import '../support/test_users.dart';

const _pending = 'This section is not available in this version yet.';

void main() {
  Future<void> pressSystemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('a general manager signs in to the dashboard', (tester) async {
    await launchApp(tester);

    await signIn(tester);

    expect(shownTabs(tester), [
      'Home',
      'Sensors',
      'Alerts',
      'Equipment',
      'More',
    ]);
    expect(shownTitle(tester), 'Home');
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Test Laboratory'), findsOneWidget);
    expect(find.text(_pending), findsOneWidget);
  });

  testWidgets('a technician has no equipment tab', (tester) async {
    final gateway = FakeIdentityGateway(user: testUser(role: 'labTechnician'));
    await launchApp(tester, gateway: gateway);
    await signIn(tester);

    expect(shownTabs(tester), ['Home', 'Sensors', 'Alerts', 'More']);

    await openTab(tester, 'More');
    expect(find.text('Facilities & assets'), findsOneWidget);
    expect(find.text('My profile'), findsOneWidget);
    expect(find.text('Environmental compliance'), findsNothing);
    expect(find.text('Users & permissions'), findsNothing);
  });

  testWidgets('without the dashboard permission it opens More', (tester) async {
    final gateway = FakeIdentityGateway(
      user: testUser(role: 'labTechnician', permissions: {'sensors.view'}),
    );
    await launchApp(tester, gateway: gateway);
    await signIn(tester);

    expect(shownTitle(tester), 'More');

    // There is no Home to go back to, so the system back leaves the app.
    await openTab(tester, 'Sensors');
    final scope = find.byWidgetPredicate((widget) => widget is PopScope);
    expect((tester.widget(scope) as PopScope).canPop, isTrue);
  });

  testWidgets('with a single destination there is no bottom bar', (
    tester,
  ) async {
    final gateway = FakeIdentityGateway(
      user: testUser(role: 'labTechnician', permissions: {}),
    );
    await launchApp(tester, gateway: gateway);
    await signIn(tester);

    expect(find.byType(NavigationBar), findsNothing);
    expect(shownTitle(tester), 'More');
    expect(find.text('Sign out'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back closes the profile, then the section, then the tab', (
    tester,
  ) async {
    await launchApp(tester);
    await signIn(tester);
    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text('Environmental compliance'));
    expect(shownTitle(tester), 'Compliance');
    await tapAndSettle(tester, find.byTooltip('Open my profile'));
    expect(shownTitle(tester), 'My profile');

    await tapAndSettle(tester, find.byTooltip('Back'));
    expect(shownTitle(tester), 'Compliance');
    await pressSystemBack(tester);
    expect(shownTitle(tester), 'More');
    expect(find.byTooltip('Back'), findsNothing);
    await pressSystemBack(tester);
    expect(shownTitle(tester), 'Home');
  });

  testWidgets('tells Android when the app handles the back button', (
    tester,
  ) async {
    final reported = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          reported.add(call.arguments as bool);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await launchApp(tester);
    await signIn(tester);
    expect(reported.last, isFalse);

    await openTab(tester, 'Sensors');
    expect(reported.last, isTrue);
    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text('Remote control'));
    expect(reported.last, isTrue);

    await pressSystemBack(tester);
    expect(reported.last, isTrue);
    await pressSystemBack(tester);
    expect(reported.last, isFalse);
  });

  testWidgets('a screen closed with Navigator.pop stays closed', (
    tester,
  ) async {
    await launchApp(tester);
    await signIn(tester);
    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text('Remote control'));

    Navigator.of(tester.element(find.text(_pending))).pop();
    await tester.pumpAndSettle();
    await tapAndSettle(tester, find.byTooltip('Cambiar a español'));

    expect(shownTitle(tester), 'Más');
    expect(find.text(_pending), findsNothing);
  });

  testWidgets('choosing a tab closes the open screen', (tester) async {
    await launchApp(tester);
    await signIn(tester);
    await tapAndSettle(tester, find.byTooltip('Open my profile'));

    await openTab(tester, 'Sensors');

    expect(shownTitle(tester), 'Sensors');
    expect(find.byTooltip('Back'), findsNothing);
  });

  testWidgets('a shared change keeps the open screen', (tester) async {
    await launchApp(tester);
    await signIn(tester);
    await openTab(tester, 'More');
    await tapAndSettle(tester, find.text('Reports & analytics'));

    await tapAndSettle(tester, find.byTooltip('Cambiar a español'));

    expect(shownTitle(tester), 'Reportes y análisis');
    expect(find.byTooltip('Volver'), findsOneWidget);
  });

  testWidgets('signing out returns at once and revokes the token', (
    tester,
  ) async {
    final gateway = FakeIdentityGateway()
      ..logoutError = const ApiNetworkException(NetworkProblem.timeout);
    await launchApp(tester, gateway: gateway);
    await signIn(tester);
    await openTab(tester, 'More');

    await tapAndSettle(tester, find.text('Sign out'));

    expect(find.byKey(const Key('signInButton')), findsOneWidget);
    expect(gateway.calls.last, 'logout token-1');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('loginPassword')))
          .controller!
          .text,
      isEmpty,
    );
    expect(tester.takeException(), isNull);

    // A new session starts at Home, not where the previous one ended.
    await signIn(tester);
    expect(shownTitle(tester), 'Home');
  });

  testWidgets('a platform administrator only has profile and sign out', (
    tester,
  ) async {
    final gateway = FakeIdentityGateway(user: testUser(role: 'platformAdmin'));
    await launchApp(tester, gateway: gateway);
    await signIn(tester);

    expect(find.byType(NavigationBar), findsNothing);
    expect(shownTitle(tester), 'Platform console');
    expect(
      find.textContaining('console is not available in this version'),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.byTooltip('Open my profile'));
    expect(find.text('SafeLab Administrator'), findsOneWidget);
    expect(find.text('Organization'), findsNothing);
    expect(find.text('Subscription & billing'), findsNothing);
    await pressSystemBack(tester);

    await tapAndSettle(tester, find.text('Sign out'));
    expect(find.byKey(const Key('signInButton')), findsOneWidget);
  });
}
