import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:safelab_flutter_app/shared/application/api_client.dart';
import 'package:safelab_flutter_app/shared/application/api_exception.dart';
import 'package:safelab_flutter_app/shared/infrastructure/http/safelab_api_client.dart';

/// Short limits, so that time-outs can be tested against a local server.
const _timeouts = ApiTimeouts(
  connect: Duration(seconds: 2),
  read: Duration(milliseconds: 300),
  call: Duration(milliseconds: 700),
  retryDelay: Duration(milliseconds: 100),
);

const _writes = [
  ApiMethod.post,
  ApiMethod.put,
  ApiMethod.patch,
  ApiMethod.delete,
];

class _Received {
  _Received(HttpRequest request, this.body)
    : method = request.method,
      path = request.uri.path,
      headers = {
        for (final name in [
          'accept',
          'accept-language',
          'authorization',
          'content-type',
        ])
          name: request.headers.value(name),
      };

  final String method;
  final String path;
  final String body;
  final Map<String, String?> headers;
}

class _FailingClient extends http.BaseClient {
  _FailingClient(this.error);

  final Object error;
  int attempts = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    attempts++;
    throw error;
  }
}

Future<void> _reply(HttpRequest request, int status, [Object? json]) async {
  request.response.statusCode = status;
  if (json != null) {
    request.response.headers.contentType = ContentType.json;
    request.response.add(utf8.encode(jsonEncode(json)));
  }
  await request.response.close();
}

Future<void> _replyText(HttpRequest request, int status, String text) async {
  request.response.statusCode = status;
  request.response.write(text);
  await request.response.close();
}

Matcher _networkFailure(NetworkProblem problem) => throwsA(
  isA<ApiNetworkException>().having((e) => e.problem, 'problem', problem),
);

Matcher _httpFailure(int status) =>
    throwsA(isA<ApiHttpException>().having((e) => e.status, 'status', status));

void main() {
  late HttpServer server;
  late List<_Received> received;
  late Future<void> Function(HttpRequest request) respond;
  String? token;
  var language = 'en-US';

  setUp(() async {
    received = [];
    token = 'session-token';
    language = 'en-US';
    respond = (request) => _reply(request, 200, {'ok': true});
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      try {
        received.add(
          _Received(request, await utf8.decoder.bind(request).join()),
        );
        await respond(request);
      } catch (_) {
        // The client may give up while the server is still answering.
      }
    });
  });

  tearDown(() => server.close(force: true));

  SafeLabApiClient client({http.Client? httpClient}) {
    final api = SafeLabApiClient(
      accessToken: () => token,
      languageTag: () => language,
      baseUrl: Uri.parse('http://127.0.0.1:${server.port}/api/v1'),
      timeouts: _timeouts,
      httpClient: httpClient,
    );
    addTearDown(api.close);
    return api;
  }

  test('uses the production API and the time limits of Android', () {
    expect(
      safeLabApiBaseUrl.toString(),
      'https://safelab-platform-api.onrender.com/api/v1',
    );
    const timeouts = ApiTimeouts();
    expect(timeouts.connect, const Duration(seconds: 15));
    expect(timeouts.read, const Duration(seconds: 75));
    expect(timeouts.call, const Duration(seconds: 90));
    expect(timeouts.retryDelay, const Duration(milliseconds: 1500));
  });

  group('requests', () {
    test('carry the token and the current language', () async {
      final api = client();

      await api.send(ApiMethod.get, '/integration/bootstrap');
      language = 'es-419';
      await api.send(ApiMethod.get, '/integration/bootstrap');

      expect(received.first.method, 'GET');
      expect(received.first.path, '/api/v1/integration/bootstrap');
      expect(received.first.headers['accept'], 'application/json');
      expect(received.first.headers['authorization'], 'Bearer session-token');
      expect(received.first.headers['accept-language'], 'en-US');
      expect(received.last.headers['accept-language'], 'es-419');
    });

    test('send an empty object when a write has no data', () async {
      final api = client();

      for (final method in ApiMethod.values) {
        await api.send(method, '/resource');
      }

      expect(
        {for (final request in received) request.method: request.body},
        {'GET': '', 'POST': '{}', 'PUT': '{}', 'PATCH': '{}', 'DELETE': ''},
      );
      expect(received.first.headers['content-type'], isNull);
    });

    test('send data as UTF-8 JSON', () async {
      await client().send(
        ApiMethod.post,
        '/resource',
        body: {'name': 'Refrigeración', 'value': 4},
      );

      expect(jsonDecode(received.single.body), {
        'name': 'Refrigeración',
        'value': 4,
      });
      expect(
        received.single.headers['content-type'],
        'application/json; charset=utf-8',
      );
    });

    test('omit the token when not authorized, unless one is given', () async {
      final api = client();

      await api.send(ApiMethod.post, '/auth/login', authorized: false);
      await api.send(
        ApiMethod.post,
        '/auth/logout',
        authorized: false,
        tokenOverride: 'closed-token',
      );

      expect(received.first.headers['authorization'], isNull);
      expect(received.last.headers['authorization'], 'Bearer closed-token');
    });

    test('are not sent without a session when they need one', () async {
      token = null;

      await expectLater(
        client().send(ApiMethod.get, '/resource'),
        throwsStateError,
      );
      expect(received, isEmpty);
    });
  });

  group('responses', () {
    test('without content give an empty object', () async {
      respond = (request) => _reply(request, 204);

      expect(await client().send(ApiMethod.delete, '/resource'), isEmpty);
    });

    test('are read as UTF-8', () async {
      respond = (request) => _reply(request, 200, {'name': 'Cámara fría'});

      expect(await client().send(ApiMethod.get, '/resource'), {
        'name': 'Cámara fría',
      });
    });

    test('with an error keep the status, code and message', () async {
      respond = (request) => _reply(request, 403, {
        'status': 403,
        'code': 'ACCOUNT_NOT_ACTIVE',
        'message': 'The account is not active.',
      });

      await expectLater(
        client().send(ApiMethod.post, '/auth/login', authorized: false),
        throwsA(
          isA<ApiHttpException>()
              .having((e) => e.status, 'status', 403)
              .having((e) => e.code, 'code', 'ACCOUNT_NOT_ACTIVE')
              .having(
                (e) => e.message,
                'message',
                'The account is not active.',
              ),
        ),
      );
    });

    test('with an error and no message name the request', () async {
      respond = (request) => _replyText(request, 404, '<html></html>');

      await expectLater(
        client().send(ApiMethod.get, '/missing'),
        throwsA(
          isA<ApiHttpException>().having(
            (e) => e.message,
            'message',
            'HTTP 404 al ejecutar /api/v1/missing',
          ),
        ),
      );
    });

    test('that are not a JSON object fail without a retry', () async {
      for (final text in ['<html></html>', '[1, 2]']) {
        received.clear();
        respond = (request) => _replyText(request, 200, text);

        await expectLater(
          client().send(ApiMethod.get, '/resource'),
          throwsFormatException,
        );
        expect(received, hasLength(1));
      }
    });
  });

  group('retry', () {
    for (final status in [502, 503, 504]) {
      test('repeats a read once after HTTP $status', () async {
        respond = (request) => received.length == 1
            ? _reply(request, status)
            : _reply(request, 200, {'ok': true});

        final watch = Stopwatch()..start();
        final response = await client().send(ApiMethod.get, '/resource');

        expect(response, {'ok': true});
        expect(received, hasLength(2));
        expect(watch.elapsed, greaterThanOrEqualTo(_timeouts.retryDelay));
      });
    }

    test('gives up after the second failed read', () async {
      respond = (request) => _reply(request, 503);

      await expectLater(
        client().send(ApiMethod.get, '/resource'),
        _httpFailure(503),
      );
      expect(received, hasLength(2));
    });

    for (final status in [400, 401, 403, 404, 500]) {
      test('does not repeat a read after HTTP $status', () async {
        respond = (request) => _reply(request, status);

        await expectLater(
          client().send(ApiMethod.get, '/resource'),
          _httpFailure(status),
        );
        expect(received, hasLength(1));
      });
    }

    for (final method in _writes) {
      test('never repeats ${method.name.toUpperCase()}', () async {
        respond = (request) => _reply(request, 503);

        await expectLater(
          client().send(method, '/resource'),
          _httpFailure(503),
        );
        expect(received, hasLength(1));
      });
    }
  });

  group('time limits', () {
    test('a silent server times out and a read is repeated', () async {
      respond = (_) => Completer<void>().future;

      await expectLater(
        client().send(ApiMethod.get, '/resource'),
        _networkFailure(NetworkProblem.timeout),
      );
      expect(received, hasLength(2));
    });

    test('a timed out write is not repeated', () async {
      respond = (_) => Completer<void>().future;

      await expectLater(
        client().send(ApiMethod.post, '/resource'),
        _networkFailure(NetworkProblem.timeout),
      );
      // Leaves time for a wrong retry to arrive.
      await Future<void>.delayed(_timeouts.retryDelay * 3);
      expect(received, hasLength(1));
    });

    test('a body that stops arriving times out', () async {
      respond = (request) async {
        request.response
          ..bufferOutput = false
          ..write('{"partial":');
        await request.response.flush();
        await Completer<void>().future;
      };

      await expectLater(
        client().send(ApiMethod.post, '/resource'),
        _networkFailure(NetworkProblem.timeout),
      );
    });

    test('the whole call is limited even if data keeps arriving', () async {
      respond = (request) async {
        request.response.bufferOutput = false;
        for (var part = 0; part < 30; part++) {
          request.response.write(' ');
          await request.response.flush();
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        await request.response.close();
      };

      final watch = Stopwatch()..start();
      await expectLater(
        client().send(ApiMethod.post, '/resource'),
        _networkFailure(NetworkProblem.timeout),
      );

      expect(watch.elapsed, greaterThanOrEqualTo(_timeouts.call));
      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });
  });

  group('network failures', () {
    test('report a refused connection', () async {
      final api = client();
      await server.close(force: true);

      await expectLater(
        api.send(ApiMethod.get, '/resource'),
        _networkFailure(NetworkProblem.connection),
      );
    });

    final temporary = {
      'an unknown host': (
        const SocketException("Failed host lookup: 'unknown.invalid'"),
        NetworkProblem.dns,
      ),
      'a connection time-out': (
        const SocketException('HTTP connection timed out after 0:00:15'),
        NetworkProblem.timeout,
      ),
      'a reset connection': (
        const SocketException('Connection reset by peer'),
        NetworkProblem.connection,
      ),
    };
    temporary.forEach((name, failure) {
      final (error, problem) = failure;
      test('repeat only reads after $name', () async {
        final reading = _FailingClient(error);
        await expectLater(
          client(httpClient: reading).send(ApiMethod.get, '/resource'),
          _networkFailure(problem),
        );
        expect(reading.attempts, 2);

        for (final method in _writes) {
          final writing = _FailingClient(error);
          await expectLater(
            client(httpClient: writing).send(method, '/resource'),
            _networkFailure(problem),
          );
          expect(writing.attempts, 1, reason: method.name);
        }
      });
    });

    final permanent = {
      'a TLS failure': const HandshakeException('bad certificate'),
      'a protocol failure': http.ClientException('connection closed'),
    };
    permanent.forEach((name, error) {
      test('do not repeat anything after $name', () async {
        final failing = _FailingClient(error);

        await expectLater(
          client(httpClient: failing).send(ApiMethod.get, '/resource'),
          _networkFailure(NetworkProblem.connection),
        );
        expect(failing.attempts, 1);
      });
    });
  });
}
