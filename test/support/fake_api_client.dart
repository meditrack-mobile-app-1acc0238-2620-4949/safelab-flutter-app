import 'dart:async';
import 'dart:convert';

import 'package:safelab_flutter_app/shared/application/api_client.dart';

/// Records the requests that would be sent. Nothing leaves the test.
class FakeApiClient implements ApiClient {
  /// What the next requests fail with.
  Exception? error;

  /// While set, the next answers wait until it is completed.
  Completer<void>? gate;

  /// What the next requests answer.
  Map<String, dynamic> answer = const {};

  /// Whether each request was sent with the session token.
  final authorizations = <bool>[];

  /// Runs when a request is accepted, to simulate what the server saves.
  void Function()? onSaved;

  /// Requests received, in order, as "METHOD path body".
  final requests = <String>[];

  @override
  Future<Map<String, dynamic>> send(
    ApiMethod method,
    String path, {
    Map<String, dynamic>? body,
    bool authorized = true,
    String? tokenOverride,
  }) async {
    requests.add(
      '${method.name.toUpperCase()} $path'
      '${body == null ? '' : ' ${jsonEncode(body)}'}',
    );
    authorizations.add(authorized);
    await gate?.future;
    if (error != null) throw error!;
    onSaved?.call();
    return answer;
  }
}
