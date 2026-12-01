import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const actuatorsView = CollectionView(
  collection: RecordCollection.actuators,
  titleEn: 'Remote devices',
  titleEs: 'Dispositivos remotos',
  subtitle: codeOrFacility,
);

const remoteCommandsView = CollectionView(
  collection: RecordCollection.remoteCommands,
  titleEn: 'Command history',
  titleEs: 'Historial de comandos',
  title: idTitle,
  subtitle: _commandSubtitle,
);

String _commandSubtitle(DataRecord command) =>
    joinFields(command, 'command', 'device');
