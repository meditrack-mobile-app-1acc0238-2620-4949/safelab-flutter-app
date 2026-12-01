import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/presentation/prepared_change.dart';
import '../../shared/presentation/record_action.dart';
import '../../shared/presentation/record_editor.dart';
import '../application/maintenance_gateway.dart';
import '../domain/maintenance_input.dart';

class MaintenanceEditor extends StatefulWidget {
  const MaintenanceEditor({
    super.key,
    required this.state,
    required this.record,
    required this.gateway,
    required this.onSave,
    required this.onClose,
  });
  final SafeLabState state;
  final DataRecord record;
  final MaintenanceGateway gateway;
  final SubmitChange? onSave;
  final VoidCallback onClose;

  @override
  State<MaintenanceEditor> createState() => _MaintenanceEditorState();
}

class _MaintenanceEditorState extends State<MaintenanceEditor> {
  late final _status = _controller('status');
  late final _notes = _controller('notes');
  late final _responsible = _controller('responsible');

  TextEditingController _controller(String field) =>
      TextEditingController(text: widget.record.text(field));

  @override
  void dispose() {
    for (final controller in [_status, _notes, _responsible]) {
      controller.dispose();
    }
    super.dispose();
  }

  PreparedChange _prepare() {
    final id = widget.record.id;
    final changes = MaintenanceChanges(
      status: _status.text.trim(),
      notes: _notes.text.trim(),
      responsible: _responsible.text.trim(),
    );
    return ReadyChange(() => widget.gateway.update(id, changes));
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.state.t;
    return RecordEditor(
      state: widget.state,
      prepare: _prepare,
      onSave: widget.onSave,
      onClose: widget.onClose,
      fields: [
        EditorField(controller: _status, label: t('Status', 'Estado')),
        EditorField(controller: _notes, label: t('Notes', 'Observaciones')),
        EditorField(
          controller: _responsible,
          label: t('Responsible', 'Responsable'),
        ),
      ],
    );
  }
}
