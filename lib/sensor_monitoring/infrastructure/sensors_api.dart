import '../../shared/application/api_client.dart';
import '../application/sensors_gateway.dart';
import '../domain/sensor_input.dart';

/// [SensorsGateway] over the SafeLab API, with the data the Android app sends.
class SensorsApi implements SensorsGateway {
  const SensorsApi(this._client);

  static const _path = '/sensormonitoring/sensors';

  final ApiClient _client;

  @override
  Future<void> create(NewSensor sensor) => _client.send(
    ApiMethod.post,
    _path,
    body: {
      'name': sensor.name,
      'code': sensor.code,
      'type': 'temperature',
      'unit': '°C',
      'value': 4,
      'min': 2,
      'max': 8,
      'connection': 'online',
      'status': 'normal',
      'facilityId': sensor.facilityId,
      'assetId': sensor.assetId,
    },
  );

  @override
  Future<void> configure(String sensorId, SensorChanges changes) =>
      _client.send(
        ApiMethod.patch,
        _pathOf(sensorId),
        body: {
          'name': changes.name,
          'code': changes.code,
          'unit': changes.unit,
          'min': changes.min,
          'max': changes.max,
        },
      );

  @override
  Future<void> recordReading(String sensorId, double value) => _client.send(
    ApiMethod.patch,
    '${_pathOf(sensorId)}/reading',
    body: {'value': value},
  );

  @override
  Future<void> delete(String sensorId) =>
      _client.send(ApiMethod.delete, _pathOf(sensorId));

  static String _pathOf(String sensorId) =>
      '$_path/${Uri.encodeComponent(sensorId)}';
}
