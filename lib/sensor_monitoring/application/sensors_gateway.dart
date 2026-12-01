import '../domain/sensor_input.dart';

/// Port for the changes of sensors.
abstract interface class SensorsGateway {
  Future<void> create(NewSensor sensor);

  Future<void> configure(String sensorId, SensorChanges changes);

  /// The server raises an alert if the value is outside the limits.
  Future<void> recordReading(String sensorId, double value);

  /// The server refuses while other records are linked to it.
  Future<void> delete(String sensorId);
}
