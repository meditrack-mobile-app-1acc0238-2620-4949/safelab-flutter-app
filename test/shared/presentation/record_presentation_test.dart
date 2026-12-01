import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/alerts_incidents/presentation/alert_views.dart';
import 'package:safelab_flutter_app/audit_traceability/presentation/audit_views.dart';
import 'package:safelab_flutter_app/environmental_compliance/presentation/compliance_views.dart';
import 'package:safelab_flutter_app/facility_assets/presentation/facility_views.dart';
import 'package:safelab_flutter_app/sensor_monitoring/presentation/sensor_views.dart';
import 'package:safelab_flutter_app/shared/domain/workspace.dart';
import 'package:safelab_flutter_app/shared/presentation/record_detail_dialog.dart';
import 'package:safelab_flutter_app/shared/presentation/records_screen.dart';
import 'package:safelab_flutter_app/shared/presentation/status_labels.dart';

import '../../support/test_data.dart';

String _en(String en, String es) => en;
String _es(String en, String es) => es;

void main() {
  test('summarises records like Android', () {
    final probe = sensor('1', 'Freezer probe', value: 4.0);
    expect(sensorsView.title(probe), 'Freezer probe');
    expect(sensorsView.subtitle(probe), 'SEN-1 · 4.0 °C');
    expect(equipmentView.title(record('a', {'name': ' ', 'title': 'T'})), 'T');
    expect(facilitiesView.title(record('f', {'code': 'F-1'})), 'F-1');
    expect(facilitiesView.title(record('f')), 'f');
    expect(
      facilitiesView.subtitle(record('f', {'facilityId': 'fac-2'})),
      'fac-2',
    );
    expect(auditLogsView.title(record('log-1', {'name': 'x'})), 'log-1');
    expect(
      complianceEvaluationsView.subtitle(
        record('e', {'ruleId': 'r1', 'value': 9}),
      ),
      'r1 · 9',
    );
    expect(
      incidentsView.subtitle(record('i', {'description': 'Open door'})),
      'Open door',
    );
  });

  test('searches every field and its name, ignoring case', () {
    final probe = sensor('1', 'Freezer probe');

    expect(matchesSearch(probe, ''), isTrue);
    expect(matchesSearch(probe, 'FREEZER'), isTrue);
    expect(matchesSearch(probe, 'sen-1'), isTrue);
    expect(matchesSearch(probe, 'connection'), isTrue);
    expect(matchesSearch(probe, 'humidity'), isFalse);
  });

  test('colors a status by its meaning', () {
    StatusTone tone(String value, [RecordCollection? collection]) =>
        statusTone(value, collection);

    expect(tone('active', RecordCollection.alerts), StatusTone.critical);
    expect(tone('active', RecordCollection.complianceRules), StatusTone.good);
    expect(tone('Completed'), StatusTone.good);
    expect(tone('acknowledged'), StatusTone.caution);
    expect(tone('open'), StatusTone.critical);
    // As in Android, which only knows the spelling with underscores.
    expect(tone('out-of-range'), StatusTone.neutral);
  });

  test('names statuses in both languages', () {
    expect(statusLabel('out-of-range', _en), 'Out-of-range');
    expect(statusLabel('out-of-range', _es), 'Fuera de rango');
    expect(statusLabel('Completed', _es), 'Completado');
    expect(statusLabel('something_new', _es), 'Something_new');
    expect(statusLabel('', _en), isEmpty);
  });

  test('shows the first 18 fields without secrets or nested values', () {
    final fields = detailFields(
      record('r', {
        'password': 'x',
        'token': 'x',
        'resourceIds': ['a'],
        'facilityIds': ['b'],
        'nested': {'a': 1},
        'missing': null,
        for (var i = 0; i < 30; i++) 'field$i': i,
      }),
    );

    // `id`, the nested one and the null one count among the 18.
    expect(fields.map((field) => field.key), [
      'id',
      for (var i = 0; i < 15; i++) 'field$i',
    ]);
  });

  test('labels fields in the language of the app', () {
    expect(fieldLabel('facilityId', _es), 'ID de sede');
    expect(fieldLabel('lastInspection', _es), 'last Inspection');
  });
}
