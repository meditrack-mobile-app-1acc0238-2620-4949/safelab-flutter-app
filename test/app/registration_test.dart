import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';

import '../support/app_robot.dart';
import '../support/fake_api_client.dart';

void main() {
  final create = find.byKey(const Key('createAccount'));
  final accept = find.byKey(const Key('acceptTerms'));

  Future<FakeApiClient> openRegistration(WidgetTester tester) async {
    final api = FakeApiClient()..answer = const {'userId': 'user-9'};
    await launchApp(tester, api: api);
    await tapAndSettle(tester, find.byKey(const Key('openRegister')));
    return api;
  }

  Future<void> fill(WidgetTester tester, Map<String, String> fields) async {
    for (final MapEntry(:key, :value) in fields.entries) {
      await tester.enterText(find.byKey(Key(key)), value);
    }
    await tester.pumpAndSettle();
  }

  const person = {
    'firstName': 'Ana',
    'lastName': 'Rojas',
    'phone': '999888777',
    'password': 'Invented123@',
    'confirmation': 'Invented123@',
  };
  const company = {
    'companyName': 'Test Laboratory',
    'ruc': '20123456789',
    'corporateEmail': 'office@example.test',
    'email': 'ana@example.test',
    ...person,
  };

  testWidgets('sends nothing until the terms are accepted', (tester) async {
    final api = await openRegistration(tester);
    await fill(tester, company);

    await tapAndSettle(tester, create);
    expect(
      find.text('Accept the Terms and Conditions to create your account.'),
      findsOneWidget,
    );
    expect(api.requests, isEmpty);

    await tapAndSettle(tester, accept);
    await tapAndSettle(tester, create);

    expect(
      api.requests.single,
      startsWith('POST /auth/register/company {"firstName":"Ana"'),
    );
    expect(
      find.text('Account pending verification. Reference: user-9'),
      findsOneWidget,
    );
    await tapAndSettle(tester, find.text('Continue'));
    expect(find.byKey(const Key('signInButton')), findsOneWidget);
  });

  testWidgets('shows the draft terms and keeps what was typed', (tester) async {
    await openRegistration(tester);
    await fill(tester, company);

    await tapAndSettle(tester, find.text('Read the Terms and Conditions'));
    expect(
      find.text('Draft under review: this is not the final version.'),
      findsOneWidget,
    );
    expect(find.textContaining('1. What SafeLab is'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Test Laboratory'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('signInButton')), findsOneWidget);
  });

  testWidgets('joins with an invitation and shows why it fails', (
    tester,
  ) async {
    final api = await openRegistration(tester);
    api.error = const ApiHttpException(
      status: 409,
      message: 'The invitation has expired.',
    );
    await tapAndSettle(tester, find.text('I have an invitation'));
    expect(find.byKey(const Key('email')), findsNothing);
    await fill(tester, {'invitationCode': 'abcd', ...person});
    await tapAndSettle(tester, accept);

    await tapAndSettle(tester, create);

    expect(find.text('The invitation has expired.'), findsOneWidget);
    expect(api.requests.single, contains('"code":"ABCD"'));
    expect(find.text('abcd'.toUpperCase()), findsOneWidget);
  });

  testWidgets('does not leave nor send twice while sending', (tester) async {
    final api = await openRegistration(tester);
    api.gate = Completer();
    await fill(tester, company);
    await tapAndSettle(tester, accept);
    await tester.tap(create);
    await tester.pump(const Duration(seconds: 1));

    await tester.binding.handlePopRoute();
    await tester.tap(create, warnIfMissed: false);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Creating account...'), findsOneWidget);
    expect(api.requests, hasLength(1));

    api.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('fits a narrow phone with text at 200 %', (tester) async {
    await openRegistration(tester);
    tester.view.physicalSize = const Size(360, 740);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final terms = find.text('Read the Terms and Conditions');
    await tester.ensureVisible(terms);
    await tapAndSettle(tester, terms);

    expect(tester.takeException(), isNull);
  });
}
