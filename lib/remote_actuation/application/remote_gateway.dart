import '../domain/remote_command.dart';

/// Port for remote commands.
abstract interface class RemoteGateway {
  Future<void> send(String actuatorId, RemoteCommand command);
}
