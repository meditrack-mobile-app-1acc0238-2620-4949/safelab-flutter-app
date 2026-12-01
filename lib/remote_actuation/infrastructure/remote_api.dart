import '../../shared/application/api_client.dart';
import '../application/remote_gateway.dart';
import '../domain/remote_command.dart';

/// [RemoteGateway] over the SafeLab API.
class RemoteApi implements RemoteGateway {
  const RemoteApi(this._client);

  final ApiClient _client;

  @override
  Future<void> send(String actuatorId, RemoteCommand command) => _client.send(
    ApiMethod.post,
    '/remoteactuation/actuators/${Uri.encodeComponent(actuatorId)}/commands',
    body: {'command': command.apiName},
  );
}
