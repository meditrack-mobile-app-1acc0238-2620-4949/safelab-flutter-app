import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';

import '../support/app_robot.dart';
import '../support/change_app.dart';

const _tick = Duration(seconds: 15);

void main() {
  final edit = find.byKey(const Key('editProfile'));
  final save = find.byKey(const Key('saveProfile'));
  final city = find.byKey(const Key('profileCity'));

  Future<ChangeApp> openEditor(WidgetTester tester) async {
    final app = await ChangeApp.start(tester, role: 'labTechnician');
    await tapAndSettle(tester, find.byTooltip('Open my profile'));
    await tapAndSettle(tester, edit);
    return app;
  }

  testWidgets('saves without sending the email', (tester) async {
    final app = await openEditor(tester);
    await tester.enterText(city, 'Lima');

    await tapAndSettle(tester, save);

    expect(app.api.requests, [
      'PATCH /userprofiles/me {"firstName":"Ana María",'
          '"lastName":"Rojas Torres","phone":"999888777","city":"Lima",'
          '"jobTitle":""}',
    ]);
    expect(find.text('Changes saved.'), findsOneWidget);
    expect(save, findsNothing);
  });

  testWidgets('rejects another email and an age out of range', (tester) async {
    final app = await openEditor(tester);

    await tester.enterText(
      find.byKey(const Key('profileEmail')),
      'other@example.test',
    );
    await tapAndSettle(tester, save);
    expect(
      find.text('Email changes are not enabled in this API version.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const Key('profileEmail')),
      'ANA@example.test',
    );
    await tester.enterText(find.byKey(const Key('profileAge')), '17');
    await tapAndSettle(tester, save);

    expect(find.textContaining('between 18 and 120'), findsOneWidget);
    expect(app.api.requests, isEmpty);
  });

  testWidgets('keeps what was typed through updates and failures', (
    tester,
  ) async {
    final app = await openEditor(tester);
    await tester.enterText(city, 'Cusco');
    await tester.pump(_tick);
    await tester.pumpAndSettle();
    expect(typed(tester, find.widgetWithText(TextField, 'Cusco')), 'Cusco');

    app.api.error = const ApiHttpException(
      status: 400,
      message: 'The phone is not valid.',
    );
    await tapAndSettle(tester, save);

    expect(find.text('The phone is not valid.'), findsOneWidget);
    expect(find.text('Cusco'), findsOneWidget);
    expect(app.api.requests, hasLength(1));
  });
}
