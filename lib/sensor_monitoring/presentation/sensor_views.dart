import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';

const sensorsView = CollectionView(
  collection: RecordCollection.sensors,
  titleEn: 'Sensors',
  titleEs: 'Sensores',
  subtitle: _sensorSubtitle,
);

/// Code and last reading. A reading may be a number or a text.
String _sensorSubtitle(DataRecord sensor) =>
    '${sensor.text('code')} · ${sensor.text('value')} ${sensor.text('unit')}';
