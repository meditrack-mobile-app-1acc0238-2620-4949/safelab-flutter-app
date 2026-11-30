/// Failure of a call to the SafeLab API.
sealed class ApiException implements Exception {
  const ApiException();

  /// Whether repeating a read may succeed.
  bool get isTemporary;
}

/// The server answered with an error status.
final class ApiHttpException extends ApiException {
  const ApiHttpException({
    required this.status,
    required this.message,
    this.code,
  });

  final int status;

  /// Text sent by the server in the language of the request.
  final String message;

  /// Stable identifier of the error, such as `ACCOUNT_NOT_ACTIVE`.
  final String? code;

  @override
  bool get isTemporary => status == 502 || status == 503 || status == 504;

  @override
  String toString() => 'ApiHttpException($status, $code, $message)';
}

enum NetworkProblem { dns, timeout, connection }

/// No complete answer was obtained from the server.
final class ApiNetworkException extends ApiException {
  const ApiNetworkException(
    this.problem, {
    this.isTemporary = true,
    this.cause,
  });

  final NetworkProblem problem;

  @override
  final bool isTemporary;

  final Object? cause;

  @override
  String toString() => 'ApiNetworkException(${problem.name}, $cause)';
}
