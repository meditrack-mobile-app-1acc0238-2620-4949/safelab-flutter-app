import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';

import '../../support/app_robot.dart';
import '../../support/fake_identity_gateway.dart';

const _invalid =
    'Invalid credentials. Verify your email or username and password.';
const _invalidEs =
    'Credenciales inválidas. Verifica tu correo o usuario y tu contraseña.';

ApiHttpException _http(int status) =>
    ApiHttpException(status: status, message: 'server detail');

String _typed(WidgetTester tester, String key) =>
    tester.widget<TextField>(find.byKey(Key(key))).controller!.text;

FilledButton _button(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(const Key('signInButton')));

void main() {
  testWidgets('wrong credentials keep the fields and explain why', (
    tester,
  ) async {
    final gateway = FakeIdentityGateway()..loginError = _http(401);
    await launchApp(tester, gateway: gateway);

    await signIn(tester);

    expect(find.text(_invalid), findsOneWidget);
    expect(_typed(tester, 'loginIdentifier'), 'ana@example.test');
    expect(_typed(tester, 'loginPassword'), 'invented password');
    expect(find.byType(NavigationBar), findsNothing);

    await tapAndSettle(tester, find.byTooltip('Cambiar a español'));
    expect(find.text(_invalidEs), findsOneWidget);

    await tester.enterText(find.byKey(const Key('loginPassword')), 'other');
    await tester.pump();
    expect(find.text(_invalidEs), findsNothing);
  });

  final failures = <String, (Exception, String)>{
    'an inactive account': (
      _http(403),
      'This account is pending activation. Verify your email and complete the activation flow.',
    ),
    'an unreachable server': (
      const ApiNetworkException(NetworkProblem.connection),
      'Could not connect to SafeLab. Check your connection and try again.',
    ),
    'an unavailable server': (
      _http(503),
      'The server is temporarily unavailable. Please try again.',
    ),
  };
  failures.forEach((name, failure) {
    testWidgets('explains $name', (tester) async {
      final (error, message) = failure;
      await launchApp(
        tester,
        gateway: FakeIdentityGateway()..loginError = error,
      );

      await signIn(tester);

      expect(find.text(message), findsOneWidget);
      expect(_button(tester).onPressed, isNotNull);
    });
  });

  testWidgets('a failed bootstrap does not open the app', (tester) async {
    final gateway = FakeIdentityGateway()..loadError = _http(401);
    await launchApp(tester, gateway: gateway);

    await signIn(tester);

    expect(
      find.text(
        'Your session is invalid or has expired. Please sign in again.',
      ),
      findsOneWidget,
    );
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('sends the credentials only once while waiting', (tester) async {
    final gateway = FakeIdentityGateway()..loginGate = Completer();
    await launchApp(tester, gateway: gateway);

    await signIn(tester);
    expect(_button(tester).onPressed, isNull);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(gateway.calls, hasLength(1));
    gateway.loginGate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows and hides the password', (tester) async {
    await launchApp(tester);
    bool hidden() => tester
        .widget<TextField>(find.byKey(const Key('loginPassword')))
        .obscureText;

    expect(hidden(), isTrue);
    await tapAndSettle(tester, find.byTooltip('Show password'));

    expect(hidden(), isFalse);
  });
}
