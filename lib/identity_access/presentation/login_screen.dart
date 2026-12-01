import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../app/appearance_controls.dart';
import '../../shared/widgets/safelab_widgets.dart';
import 'sign_in_messages.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.state,
    required this.onSignIn,
    required this.onToggleTheme,
    required this.onToggleLanguage,
    required this.onRegister,
    this.initialFailure,
  });
  final SafeLabState state;

  /// Why the previous session ended, shown until the user types.
  final Object? initialFailure;

  /// Completes when signed in, and fails if the sign-in is not possible.
  final Future<void> Function(String identifier, String password) onSignIn;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;
  final VoidCallback onRegister;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool obscure = true;
  bool signingIn = false;

  /// Kept as an error, so that its text follows the language.
  late Object? failure = widget.initialFailure;

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    // A write is never sent twice at once.
    if (signingIn) return;
    FocusScope.of(context).unfocus();
    setState(() {
      signingIn = true;
      failure = null;
    });
    try {
      await widget.onSignIn(email.text, password.text);
    } on Exception catch (error) {
      if (mounted) setState(() => failure = error);
    } finally {
      if (mounted) setState(() => signingIn = false);
    }
  }

  void clearFailure(String _) {
    if (failure != null) setState(() => failure = null);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final dark = state.darkMode;
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -130,
            right: -55,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: SafeLabPalette.primary.withValues(
                  alpha: dark ? .12 : .09,
                ),
              ),
            ),
          ),
          Positioned(
            top: 190,
            left: -80,
            child: Icon(
              Icons.science_outlined,
              size: 420,
              color: SafeLabPalette.primary.withValues(alpha: .075),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 7, right: 18),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            ThemeToggleButton(
                              state: state,
                              onPressed: widget.onToggleTheme,
                            ),
                            LanguageToggleButton(
                              state: state,
                              onPressed: widget.onToggleLanguage,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const BrandLogo(size: 112),
                      const SizedBox(height: 20),
                      const Text(
                        'SafeLab',
                        style: TextStyle(
                          fontSize: 41,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -.7,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        state.t(
                          'Clinical cold chain monitoring',
                          'Monitoreo de la cadena de frío clínica',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: mutedColor(context),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: SafeLabPanel(
                          padding: const EdgeInsets.fromLTRB(22, 26, 22, 25),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                state.t('Sign in', 'Iniciar sesión'),
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 23),
                              TextField(
                                key: const Key('loginIdentifier'),
                                controller: email,
                                decoration: InputDecoration(
                                  labelText: state.t(
                                    'Email or username',
                                    'Correo o usuario',
                                  ),
                                  prefixIcon: const Icon(Icons.person_outline),
                                ),
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                onChanged: clearFailure,
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                key: const Key('loginPassword'),
                                controller: password,
                                obscureText: obscure,
                                autocorrect: false,
                                enableSuggestions: false,
                                onChanged: clearFailure,
                                onSubmitted: (_) => submit(),
                                decoration: InputDecoration(
                                  labelText: state.t('Password', 'Contraseña'),
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    tooltip: obscure
                                        ? state.t(
                                            'Show password',
                                            'Mostrar contraseña',
                                          )
                                        : state.t(
                                            'Hide password',
                                            'Ocultar contraseña',
                                          ),
                                    icon: Icon(
                                      obscure
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                                    onPressed: () =>
                                        setState(() => obscure = !obscure),
                                  ),
                                ),
                              ),
                              if (failure != null) ...[
                                const SizedBox(height: 12),
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    describeSignInError(failure!, state.t),
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 19),
                              FilledButton(
                                key: const Key('signInButton'),
                                onPressed: signingIn ? null : submit,
                                child: Text(
                                  state.t('Sign in', 'Iniciar sesión'),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    state.t(
                                      "Don't have an account?",
                                      '¿No tienes cuenta?',
                                    ),
                                  ),
                                  TextButton(
                                    key: const Key('openRegister'),
                                    onPressed: widget.onRegister,
                                    child: Text(
                                      state.t('Register', 'Registrarse'),
                                    ),
                                  ),
                                ],
                              ),
                              Center(
                                child: TextButton(
                                  // Password recovery does nothing in Android
                                  // either: the API does not offer it.
                                  onPressed: () {},
                                  child: Text(
                                    state.t(
                                      'Forgot password?',
                                      '¿Olvidaste tu contraseña?',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
