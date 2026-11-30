/// HTTP methods used against the SafeLab API.
enum ApiMethod { get, post, put, patch, delete }

/// Port to the SafeLab REST API.
///
/// Calls fail with an `ApiException` when the server rejects them or cannot be
/// reached.
abstract interface class ApiClient {
  /// Sends a request to [path], relative to the API base URL, and returns the
  /// JSON object of the response, or an empty map when there is no content.
  ///
  /// Authorized calls use the token of the current session. [tokenOverride]
  /// replaces it, for example to revoke a session that was already closed.
  Future<Map<String, dynamic>> send(
    ApiMethod method,
    String path, {
    Map<String, dynamic>? body,
    bool authorized = true,
    String? tokenOverride,
  });
}
