import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';
import 'package:safelab_flutter_app/shared/presentation/error_messages.dart';

ApiHttpException _http(int status) =>
    ApiHttpException(status: status, message: 'server detail');

void main() {
  final cases = <Object, (String, String)>{
    const ApiNetworkException(NetworkProblem.dns): (
      'Could not find the server. Check your Internet connection and try again.',
      'No se pudo localizar el servidor. Verifica tu conexión a Internet y reintenta.',
    ),
    const ApiNetworkException(NetworkProblem.timeout): (
      'The server is taking too long to respond. Please try again shortly.',
      'El servidor está tardando en responder. Espera un momento y reintenta.',
    ),
    const ApiNetworkException(NetworkProblem.connection): (
      'Could not connect to SafeLab. Check your connection and try again.',
      'No se pudo conectar con SafeLab. Revisa tu red e inténtalo de nuevo.',
    ),
    _http(401): (
      'Your session is invalid or has expired. Please sign in again.',
      'Tu sesión no es válida o ha expirado. Vuelve a iniciar sesión.',
    ),
    _http(403): (
      'You do not have permission to perform this action.',
      'No tienes permisos para esta operación.',
    ),
    for (final status in [502, 503, 504])
      _http(status): (
        'The server is temporarily unavailable. Please try again.',
        'El servidor está temporalmente no disponible. Inténtalo de nuevo.',
      ),
    _http(409): (
      'The request could not be completed (HTTP 409).',
      'No se pudo completar la solicitud (HTTP 409).',
    ),
    const FormatException('unexpected'): (
      'Could not complete the operation. Please try again.',
      'No se pudo completar la operación. Vuelve a intentarlo.',
    ),
  };

  test('describes every failure in English and Spanish', () {
    cases.forEach((error, texts) {
      final (english, spanish) = texts;
      expect(describeError(error, (en, es) => en), english, reason: '$error');
      expect(describeError(error, (en, es) => es), spanish, reason: '$error');
    });
  });
}
