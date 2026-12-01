import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/alerts_incidents/domain/new_incident.dart';
import 'package:safelab_flutter_app/equipment_maintenance/domain/maintenance_input.dart';
import 'package:safelab_flutter_app/facility_assets/domain/asset_input.dart';
import 'package:safelab_flutter_app/sensor_monitoring/domain/sensor_input.dart';
import 'package:safelab_flutter_app/shared/domain/input_problem.dart';

import '../../support/test_data.dart';

void main() {
  test('an asset name has 3 to 120 characters', () {
    expect(isValidAssetName('ab'), isFalse);
    expect(isValidAssetName('abc'), isTrue);
    expect(isValidAssetName('a' * 120), isTrue);
    expect(isValidAssetName('a' * 121), isFalse);
  });

  test('edited equipment needs name, category, facility and a valid date', () {
    InputProblem? check({
      String name = 'Freezer',
      String category = 'Cold Storage',
      String facility = 'fac-1',
      String inspection = '',
    }) => checkAssetChanges(
      AssetChanges(
        name: name,
        category: category,
        storageUnit: '',
        location: '',
        facilityId: facility,
        status: 'compliant',
        lastInspection: inspection,
      ),
    );

    expect(check(), isNull);
    expect(check(inspection: '2026-11-30'), isNull);
    expect(check(name: 'ab'), InputProblem.assetFields);
    expect(check(category: ''), InputProblem.assetFields);
    expect(check(facility: ''), InputProblem.assetFields);
    expect(check(inspection: '30/11/2026'), InputProblem.inspectionDate);
  });

  test('only active employees of the facility can be responsible', () {
    final users = [
      record('free', {'status': 'active', 'role': 'labTechnician'}),
      record('here', {
        'status': 'active',
        'role': 'labTechnician',
        'facilityIds': ['fac-1'],
      }),
      record('there', {
        'status': 'active',
        'role': 'labTechnician',
        'facilityIds': ['fac-2'],
      }),
      record('pending', {'status': 'pending', 'role': 'labTechnician'}),
      record('manager', {'status': 'active', 'role': 'organizationAdmin'}),
      record('platform', {'status': 'active', 'role': 'platformAdmin'}),
    ];

    expect(responsibleCandidates(users, 'fac-1').map((user) => user.id), [
      'free',
      'here',
    ]);
  });

  test('sensor limits need a name and a minimum below the maximum', () {
    expect(checkSensorRange('Probe', 2, 8), isNull);
    expect(checkSensorRange('', 2, 8), InputProblem.sensorRange);
    expect(checkSensorRange('Probe', 8, 8), InputProblem.sensorRange);
    expect(checkSensorRange('Probe', null, 8), InputProblem.sensorRange);
    expect(checkSensorRange('Probe', 2, null), InputProblem.sensorRange);
  });

  test('a measure is a finite number', () {
    expect(parseMeasure(' -2.5 '), -2.5);
    for (final text in ['', 'Closed', 'NaN', 'Infinity', '1,5']) {
      expect(parseMeasure(text), isNull, reason: text);
    }
  });

  test('a new sensor code is SEN- and eight hexadecimal digits', () {
    expect(newSensorCode(Random(1)), matches(r'^SEN-[0-9A-F]{8}$'));
    expect(newSensorCode(), isNot(newSensorCode()));
  });

  test('an incident description has 8 to 500 characters', () {
    expect(isValidIncidentDescription('1234567'), isFalse);
    expect(isValidIncidentDescription('12345678'), isTrue);
    expect(isValidIncidentDescription('a' * 501), isFalse);
  });

  test('dates are written as the API expects them', () {
    expect(isoDate(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
  });
}
