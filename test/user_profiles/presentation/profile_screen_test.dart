import 'package:flutter_test/flutter_test.dart';

import '../../support/app_robot.dart';
import '../../support/fake_identity_gateway.dart';
import '../../support/test_users.dart';

void main() {
  Future<void> openProfile(WidgetTester tester, String role) async {
    await launchApp(
      tester,
      gateway: FakeIdentityGateway(user: testUser(role: role)),
    );
    await signIn(tester);
    await tapAndSettle(tester, find.byTooltip('Open my profile'));
  }

  testWidgets('shows the data of the server, without editing', (tester) async {
    await openProfile(tester, 'labTechnician');

    expect(find.text('Ana M. Rojas T.'), findsOneWidget);
    expect(find.text('@ana.test'), findsOneWidget);
    expect(find.text('ana@example.test'), findsOneWidget);
    expect(find.text('Laboratory Technician'), findsOneWidget);
    expect(find.text('Test Laboratory'), findsOneWidget);
    // Age, city and job title are not filled in.
    expect(find.text('—'), findsNWidgets(3));
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Subscription & billing'), findsNothing);
  });

  testWidgets('takes the general manager to billing', (tester) async {
    await openProfile(tester, 'organizationAdmin');

    await tapAndSettle(tester, find.text('Subscription & billing'));

    expect(shownTitle(tester), 'Subscription & billing');
  });
}
