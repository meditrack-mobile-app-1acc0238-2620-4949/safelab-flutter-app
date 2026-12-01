import '../../shared/domain/data_record.dart';

/// Commands of the API. They are simulated: no equipment is operated.
enum RemoteCommand {
  start('Start'),
  stop('Stop'),
  reset('Reset');

  const RemoteCommand(this.apiName);

  final String apiName;
}

/// Whether the actuator is offered for commands.
bool acceptsCommands(DataRecord actuator) =>
    actuator.status == 'online' && actuator.text('safetyState') == 'enabled';
