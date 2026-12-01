import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../application/registration_gateway.dart';
import 'login_screen.dart';
import 'register_screen.dart';
import 'terms_screen.dart';

/// The screens without a session: sign in, registration and the terms. Each one
/// keeps what was typed while another is above it.
class AuthFlow extends StatefulWidget {
  const AuthFlow({
    super.key,
    required this.state,
    required this.onSignIn,
    required this.registration,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    this.initialFailure,
  });
  final SafeLabState state;
  final Future<void> Function(String identifier, String password) onSignIn;
  final RegistrationGateway registration;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;

  /// Why the previous session ended.
  final Object? initialFailure;

  @override
  State<AuthFlow> createState() => _AuthFlowState();
}

class _AuthFlowState extends State<AuthFlow> {
  static const _loginKey = ValueKey('login');
  static const _registerKey = ValueKey('register');
  static const _termsKey = ValueKey('terms');

  final _navigator = GlobalKey<NavigatorState>();
  bool _registering = false;
  bool _readingTerms = false;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_registering,
    onPopInvokedWithResult: (didPop, _) {
      // A registration on its way refuses to close.
      if (!didPop) _navigator.currentState?.maybePop();
    },
    child: NotificationListener<NavigationNotification>(
      onNotification: (_) => true,
      child: Navigator(
        key: _navigator,
        pages: [
          MaterialPage(
            key: _loginKey,
            child: LoginScreen(
              state: widget.state,
              onSignIn: widget.onSignIn,
              initialFailure: widget.initialFailure,
              onRegister: () => setState(() => _registering = true),
              onToggleTheme: widget.onToggleTheme,
              onToggleLanguage: widget.onToggleLanguage,
            ),
          ),
          if (_registering)
            MaterialPage(
              key: _registerKey,
              child: RegisterScreen(
                state: widget.state,
                gateway: widget.registration,
                onBackToLogin: () => setState(() => _registering = false),
                onOpenTerms: () => setState(() => _readingTerms = true),
                onToggleTheme: widget.onToggleTheme,
                onToggleLanguage: widget.onToggleLanguage,
              ),
            ),
          if (_registering && _readingTerms)
            MaterialPage(
              key: _termsKey,
              child: TermsScreen(
                state: widget.state,
                onBack: () => setState(() => _readingTerms = false),
              ),
            ),
        ],
        onDidRemovePage: (page) {
          if (page.key == _termsKey && _readingTerms) {
            setState(() => _readingTerms = false);
          } else if (page.key == _registerKey && _registering) {
            setState(() => _registering = false);
          }
        },
      ),
    ),
  );
}
