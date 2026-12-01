import '../../shared/presentation/error_messages.dart';
import '../application/session_service.dart';

/// Text shown on the sign-in screen when signing in fails or a session ends.
String describeSignInError(Object error, Translate t) => switch (error) {
  SignInRejected(reason: SignInRejection.invalidCredentials) => t(
    'Invalid credentials. Verify your email or username and password.',
    'Credenciales inválidas. Verifica tu correo o usuario y tu contraseña.',
  ),
  SignInRejected(reason: SignInRejection.accountNotActive) => t(
    'This account is pending activation. Verify your email and complete the activation flow.',
    'Esta cuenta está pendiente de activación. Verifica tu correo y completa el flujo de activación.',
  ),
  SessionExpired(:final reason) when reason.code == 'ACCOUNT_NOT_ACTIVE' => t(
    'Your account is no longer active, so you were signed out.',
    'Tu cuenta ya no está activa, por eso se cerró la sesión.',
  ),
  SessionExpired(:final reason) => describeError(reason, t),
  _ => describeError(error, t),
};
