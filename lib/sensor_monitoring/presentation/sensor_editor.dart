import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/domain/input_problem.dart';
import '../../shared/presentation/prepared_change.dart';
import '../../shared/presentation/record_action.dart';
import '../../shared/presentation/record_editor.dart';
import '../application/sensors_gateway.dart';
import '../domain/sensor_input.dart';

/// Configuration and current reading of a sensor.
class SensorEditor extends StatefulWidget {
  const SensorEditor({
    super.key,
    required this.state,
    required this.record,
    required this.gateway,
    required this.onSave,
    required this.onClose,
    this.onlyWithinLimits = false,
  });
  final SafeLabState state;
  final DataRecord record;
  final SensorsGateway gateway;
  final SubmitChange? onSave;
  final VoidCallback onClose;

  /// For the platform administrator: a reading outside the limits would be saved
  /// without its alert, and then fail.
  final bool onlyWithinLimits;

  @override
  State<SensorEditor> createState() => _SensorEditorState();
}

class _SensorEditorState extends State<SensorEditor> {
  late final _name = _controller('name');
  late final _code = _controller('code');
  late final _unit = _controller('unit');
  late final _min = _controller('min');
  late final _max = _controller('max');
  late final _reading = _controller('value');

  TextEditingController _controller(String field) =>
      TextEditingController(text: widget.record.text(field));

  @override
  void dispose() {
    for (final controller in [_name, _code, _unit, _min, _max, _reading]) {
      controller.dispose();
    }
    super.dispose();
  }

  PreparedChange _prepare() {
    final name = _name.text.trim();
    final min = parseMeasure(_min.text);
    final max = parseMeasure(_max.text);
    final range = checkSensorRange(name, min, max);
    if (range != null) return InvalidInput(range);
    // A reading that is text, such as a door state, is deleted or replaced.
    final typed = _reading.text.trim();
    final reading = parseMeasure(typed);
    if (typed.isNotEmpty && reading == null) {
      return const InvalidInput(InputProblem.readingNotNumeric);
    }
    final id = widget.record.id;
    final changes = SensorChanges(
      name: name,
      code: _code.text.trim(),
      unit: _unit.text.trim(),
      min: min!,
      max: max!,
    );
    // Only a new value is recorded.
    final changed =
        reading != null && reading != parseMeasure(widget.record.text('value'));
    if (changed &&
        widget.onlyWithinLimits &&
        !isWithinLimits(reading, min, max)) {
      return const InvalidInput(InputProblem.platformReadingOutOfRange);
    }
    return ReadyChange(
      () => widget.gateway.configure(id, changes),
      followUp: changed
          ? () => widget.gateway.recordReading(id, reading)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.state.t;
    const number = TextInputType.numberWithOptions(decimal: true, signed: true);
    return RecordEditor(
      state: widget.state,
      prepare: _prepare,
      onSave: widget.onSave,
      onClose: widget.onClose,
      followUpFailureEn:
          'The configuration was saved, but the reading was not recorded.',
      followUpFailureEs:
          'La configuración se guardó, pero la lectura no se registró.',
      fields: [
        EditorField(
          controller: _name,
          label: t('Sensor name', 'Nombre del sensor'),
        ),
        EditorField(controller: _code, label: t('Code', 'Código')),
        EditorField(controller: _unit, label: t('Unit', 'Unidad')),
        EditorField(
          controller: _min,
          label: t('Minimum', 'Mínimo'),
          keyboardType: number,
        ),
        EditorField(
          controller: _max,
          label: t('Maximum', 'Máximo'),
          keyboardType: number,
        ),
        EditorField(
          controller: _reading,
          label: t('Current reading', 'Lectura actual'),
          keyboardType: number,
        ),
      ],
    );
  }
}
