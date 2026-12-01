import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/identity_access/infrastructure/identity_api.dart';
import 'package:safelab_flutter_app/shared/application/api_client.dart';

typedef _Call = ({
  ApiMethod method,
  String path,
  Map<String, dynamic>? body,
  bool authorized,
  String? token,
});

class _FakeApiClient implements ApiClient {
  Map<String, dynamic> answer = {};
  final calls = <_Call>[];

  @override
  Future<Map<String, dynamic>> send(
    ApiMethod method,
    String path, {
    Map<String, dynamic>? body,
    bool authorized = true,
    String? tokenOverride,
  }) async {
    calls.add((
      method: method,
      path: path,
      body: body,
      authorized: authorized,
      token: tokenOverride,
    ));
    return answer;
  }
}

Map<String, dynamic> _bootstrap({Map<String, dynamic> user = const {}}) => {
  'currentUser': {
    'id': 'user-test',
    'role': 'labTechnician',
    'organizationId': 'org-2',
    'age': 30,
    'city': null,
    'effectivePermissions': ['dashboard.view', 'sensors.view'],
    ...user,
  },
  'organizations': [
    {'id': 'org-1', 'name': 'Other'},
    {'id': 'org-2', 'name': 'Test Laboratory'},
  ],
};

void main() {
  late _FakeApiClient client;
  late IdentityApi api;

  setUp(() {
    client = _FakeApiClient();
    api = IdentityApi(client);
  });

  test('signs in without a token and returns the new one', () async {
    client.answer = {'accessToken': 'new-token'};

    expect(await api.login('ana', 'password'), 'new-token');

    final call = client.calls.single;
    expect(call.method, ApiMethod.post);
    expect(call.path, '/auth/login');
    expect(call.body, {'identifier': 'ana', 'password': 'password'});
    expect(call.authorized, isFalse);
    expect(call.token, isNull);
  });

  test('rejects a login answer without a token', () async {
    for (final answer in <Map<String, dynamic>>[
      {},
      {'accessToken': ' '},
      {'accessToken': 7},
    ]) {
      client.answer = answer;

      await expectLater(api.login('ana', 'password'), throwsFormatException);
    }
  });

  test('loads the workspace of a token from the bootstrap', () async {
    client.answer = _bootstrap();

    final user = (await api.loadWorkspace('new-token')).user;

    final call = client.calls.single;
    expect(call.method, ApiMethod.get);
    expect(call.path, '/integration/bootstrap');
    expect(call.token, 'new-token');
    expect(user.role, 'labTechnician');
    expect(user.organizationName, 'Test Laboratory');
    expect(user.age, '30');
    expect(user.city, isEmpty);
    expect(user.permissions, {'dashboard.view', 'sensors.view'});
  });

  test('names the platform when the user has no organization', () async {
    client.answer = _bootstrap(user: {'organizationId': null});

    final workspace = await api.loadWorkspace('new-token');

    expect(workspace.user.organizationName, 'SafeLab Platform');
  });

  test('grants nothing when the permissions are missing', () async {
    client.answer = _bootstrap(user: {'effectivePermissions': null});

    final workspace = await api.loadWorkspace('new-token');

    expect(workspace.user.permissions, isEmpty);
  });

  test('rejects a bootstrap without a usable user', () async {
    for (final answer in <Map<String, dynamic>>[
      {},
      _bootstrap(user: {'id': ''}),
      _bootstrap(user: {'role': null}),
    ]) {
      client.answer = answer;

      await expectLater(api.loadWorkspace('new-token'), throwsFormatException);
    }
  });

  test('revokes exactly the given token', () async {
    await api.logout('old-token');

    final call = client.calls.single;
    expect(call.method, ApiMethod.post);
    expect(call.path, '/auth/logout');
    expect(call.authorized, isFalse);
    expect(call.token, 'old-token');
  });
}
