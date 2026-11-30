import '../../shared/presentation/error_messages.dart';
import '../application/session_service.dart';

/// Text shown on the sign-in screen when signing in fails.
String describeSignInError(Object error, Translate t) => switch (error) {
  SignInRejected(reason: SignInRejection.invalidCredentials) => t(
    'Invalid credentials. Verify your email or username and password.',
    'Credenciales inválidas. Verifica tu correo o usuario y tu contraseña.',
  ),
  SignInRejected(reason: SignInRejection.accountNotActive) => t(
    'This account is pending activation. Verify your email and complete the activation flow.',
    'Esta cuenta está pendiente de activación. Verifica tu correo y completa el flujo de activación.',
  ),
  _ => describeError(error, t),
};
