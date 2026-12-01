import '../application/api_exception.dart';

/// Picks the English or Spanish version of a text.
typedef Translate = String Function(String en, String es);

/// Text shown to the user for a failure. It never exposes technical details.
String describeError(Object error, Translate t) => switch (error) {
  ApiNetworkException(problem: NetworkProblem.dns) => t(
    'Could not find the server. Check your Internet connection and try again.',
    'No se pudo localizar el servidor. Verifica tu conexión a Internet y reintenta.',
  ),
  ApiNetworkException(problem: NetworkProblem.timeout) => t(
    'The server is taking too long to respond. Please try again shortly.',
    'El servidor está tardando en responder. Espera un momento y reintenta.',
  ),
  ApiNetworkException(problem: NetworkProblem.connection) => t(
    'Could not connect to SafeLab. Check your connection and try again.',
    'No se pudo conectar con SafeLab. Revisa tu red e inténtalo de nuevo.',
  ),
  ApiHttpException(status: 401) => t(
    'Your session is invalid or has expired. Please sign in again.',
    'Tu sesión no es válida o ha expirado. Vuelve a iniciar sesión.',
  ),
  ApiHttpException(status: 403) => t(
    'You do not have permission to perform this action.',
    'No tienes permisos para esta operación.',
  ),
  ApiHttpException(status: 502 || 503 || 504) => t(
    'The server is temporarily unavailable. Please try again.',
    'El servidor está temporalmente no disponible. Inténtalo de nuevo.',
  ),
  ApiHttpException(:final status) => t(
    'The request could not be completed (HTTP $status).',
    'No se pudo completar la solicitud (HTTP $status).',
  ),
  _ => t(
    'Could not complete the operation. Please try again.',
    'No se pudo completar la operación. Vuelve a intentarlo.',
  ),
};

/// Text shown when a change is rejected. For the answers that explain a business
/// rule, the server's own message, which comes in the language of the request.
String describeChangeError(Object error, Translate t) => switch (error) {
  ApiHttpException(status: 400 || 404 || 409 || 422, :final message)
      when message.trim().isNotEmpty =>
    message,
  _ => describeError(error, t),
};

/// [describeChangeError], warning when the change may have been saved although
/// no answer arrived.
String describeFailedChange(Object error, Translate t) =>
    error is ApiNetworkException
    ? '${describeError(error, t)} ${t('The change may have been saved: check before repeating it.', 'Es posible que el cambio se haya guardado: revisa antes de repetirlo.')}'
    : describeChangeError(error, t);
