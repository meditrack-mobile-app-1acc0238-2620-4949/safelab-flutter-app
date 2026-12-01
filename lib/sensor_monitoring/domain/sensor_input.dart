import 'dart:math';

import '../../shared/domain/input_problem.dart';

/// A sensor to register. It starts as a temperature probe from 2 to 8 °C, as in
/// the Android app.
class NewSensor {
  const NewSensor({
    required this.name,
    required this.code,
    required this.facilityId,
    required this.assetId,
  });

  final String name;
  final String code;
  final String facilityId;

  /// The equipment it measures.
  final String assetId;
}

/// New configuration of a sensor.
class SensorChanges {
  const SensorChanges({
    required this.name,
    required this.code,
    required this.unit,
    required this.min,
    required this.max,
  });

  final String name;
  final String code;
  final String unit;

  /// Readings outside these limits raise an alert.
  final double min;
  final double max;
}

/// A number typed by the user, or `null` if it is not one.
double? parseMeasure(String text) {
  final value = double.tryParse(text.trim());
  return value == null || !value.isFinite ? null : value;
}

/// A name, and a minimum below the maximum.
InputProblem? checkSensorRange(String name, double? min, double? max) =>
    name.isEmpty || min == null || max == null || min >= max
    ? InputProblem.sensorRange
    : null;

/// Whether the server finds [reading] within the limits. It may keep them
/// without decimals, so both versions of each limit are respected.
bool isWithinLimits(double reading, double min, double max) =>
    reading >= min &&
    reading >= min.truncateToDouble() &&
    reading <= max &&
    reading <= max.truncateToDouble();

/// A new code such as `SEN-1A2B3C4D`.
String newSensorCode([Random? random]) {
  final source = random ?? Random.secure();
  final digits = [
    for (var i = 0; i < 8; i++) source.nextInt(16).toRadixString(16),
  ];
  return 'SEN-${digits.join().toUpperCase()}';
}
