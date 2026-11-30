import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../../application/api_client.dart';
import '../../application/api_exception.dart';

/// Production API, the same one the Android app is built against.
final Uri safeLabApiBaseUrl = Uri.parse(
  'https://safelab-platform-api.onrender.com/api/v1',
);

/// Time limits of the Android client. The server may take long to wake up.
class ApiTimeouts {
  const ApiTimeouts({
    this.connect = const Duration(seconds: 15),
    this.read = const Duration(seconds: 75),
    this.call = const Duration(seconds: 90),
    this.retryDelay = const Duration(milliseconds: 1500),
  });

  /// Maximum time to open a connection.
  final Duration connect;

  /// Maximum wait for the response headers and between parts of the body.
  final Duration read;

  /// Maximum duration of one attempt.
  final Duration call;

  /// Pause before the only retry of a read.
  final Duration retryDelay;
}

/// [ApiClient] over `package:http`.
class SafeLabApiClient implements ApiClient {
  /// [accessToken] and [languageTag] are read on every request, so the token
  /// stays wherever the session keeps it in memory.
  SafeLabApiClient({
    required this._accessToken,
    required this._languageTag,
    this.timeouts = const ApiTimeouts(),
    Uri? baseUrl,
    http.Client? httpClient,
  }) : _baseUrl = baseUrl ?? safeLabApiBaseUrl,
       _httpClient =
           httpClient ??
           IOClient(HttpClient()..connectionTimeout = timeouts.connect);

  final ApiTimeouts timeouts;
  final String? Function() _accessToken;
  final String Function() _languageTag;
  final Uri _baseUrl;
  final http.Client _httpClient;

  void close() => _httpClient.close();

  @override
  Future<Map<String, dynamic>> send(
    ApiMethod method,
    String path, {
    Map<String, dynamic>? body,
    bool authorized = true,
    String? tokenOverride,
  }) async {
    final token = tokenOverride ?? (authorized ? _requireToken() : null);
    // POST, PUT and PATCH without data still send an empty JSON object.
    final payload =
        body ??
        switch (method) {
          ApiMethod.post ||
          ApiMethod.put ||
          ApiMethod.patch => const <String, dynamic>{},
          ApiMethod.get || ApiMethod.delete => null,
        };
    final headers = {
      'Accept': 'application/json',
      'Accept-Language': _languageTag(),
      if (token != null) 'Authorization': 'Bearer $token',
      if (payload != null) 'Content-Type': 'application/json; charset=utf-8',
    };
    final bytes = payload == null ? null : utf8.encode(jsonEncode(payload));
    final uri = Uri.parse('$_baseUrl$path');

    // Only reads are repeated, and only once: repeating a write could duplicate
    // a business action, as a failure does not prove it was not processed.
    var retriesLeft = method == ApiMethod.get ? 1 : 0;
    while (true) {
      try {
        return await _attempt(method, uri, headers, bytes);
      } on ApiException catch (failure) {
        if (retriesLeft == 0 || !failure.isTemporary) rethrow;
        retriesLeft--;
        await Future<void>.delayed(timeouts.retryDelay);
      }
    }
  }

  String _requireToken() =>
      _accessToken() ??
      (throw StateError('This request requires an active session.'));

  Future<Map<String, dynamic>> _attempt(
    ApiMethod method,
    Uri uri,
    Map<String, String> headers,
    List<int>? bytes,
  ) async {
    final abort = Completer<void>();
    final request = http.AbortableRequest(
      method.name.toUpperCase(),
      uri,
      abortTrigger: abort.future,
    )..headers.addAll(headers);
    if (bytes != null) request.bodyBytes = bytes;

    final http.Response response;
    try {
      response = await _receive(request).timeout(timeouts.call);
    } on TimeoutException catch (error) {
      throw ApiNetworkException(NetworkProblem.timeout, cause: error);
    } on SocketException catch (error) {
      throw ApiNetworkException(_problemOf(error), cause: error);
    } on TlsException catch (error) {
      throw ApiNetworkException(
        NetworkProblem.connection,
        isTemporary: false,
        cause: error,
      );
    } on http.ClientException catch (error) {
      throw ApiNetworkException(
        NetworkProblem.connection,
        isTemporary: false,
        cause: error,
      );
    } finally {
      // Cancels an abandoned request. It has no effect on a completed one.
      abort.complete();
    }
    return _decode(response, uri.path);
  }

  Future<http.Response> _receive(http.BaseRequest request) async {
    final streamed = await _httpClient.send(request).timeout(timeouts.read);
    final bytes = await http.ByteStream(
      streamed.stream.timeout(timeouts.read),
    ).toBytes();
    return http.Response.bytes(bytes, streamed.statusCode);
  }

  /// `dart:io` reports these cases only through the exception message.
  static NetworkProblem _problemOf(SocketException error) {
    if (error.message.startsWith('Failed host lookup')) {
      return NetworkProblem.dns;
    }
    if (error.message.startsWith('HTTP connection timed out')) {
      return NetworkProblem.timeout;
    }
    return NetworkProblem.connection;
  }

  static Map<String, dynamic> _decode(http.Response response, String path) {
    final text = utf8.decode(response.bodyBytes, allowMalformed: true);
    final status = response.statusCode;
    if (status < 200 || status >= 300) {
      final error = _tryDecodeObject(text);
      final message = error?['message'];
      final code = error?['code'];
      throw ApiHttpException(
        status: status,
        code: code is String ? code : null,
        message: message is String && message.trim().isNotEmpty
            ? message
            : 'HTTP $status al ejecutar $path',
      );
    }
    if (text.trim().isEmpty) return <String, dynamic>{};
    final json = jsonDecode(text);
    if (json is! Map<String, dynamic>) {
      throw const FormatException('The response is not a JSON object.');
    }
    return json;
  }

  static Map<String, dynamic>? _tryDecodeObject(String text) {
    try {
      final json = jsonDecode(text);
      return json is Map<String, dynamic> ? json : null;
    } on FormatException {
      return null;
    }
  }
}
