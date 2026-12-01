import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/domain/input_problem.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/prepared_change.dart';
import '../../shared/presentation/record_action.dart';
import '../../shared/presentation/record_editor.dart';
import '../../shared/presentation/status_labels.dart';
import '../application/assets_gateway.dart';
import '../domain/asset_input.dart';

class AssetEditor extends StatefulWidget {
  const AssetEditor({
    super.key,
    required this.state,
    required this.workspace,
    required this.record,
    required this.gateway,
    required this.onSave,
    required this.onClose,
  });
  final SafeLabState state;
  final Workspace workspace;
  final DataRecord record;
  final AssetsGateway gateway;
  final SubmitChange? onSave;
  final VoidCallback onClose;

  @override
  State<AssetEditor> createState() => _AssetEditorState();
}

class _AssetEditorState extends State<AssetEditor> {
  // The fields start with the record as it was opened; later updates of the
  // data do not replace what the user is typing.
  late final _name = _controller('name');
  late final _category = _controller('category');
  late final _storageUnit = _controller('storageUnit');
  late final _location = _controller('location');
  late final _inspection = _controller('lastInspection');
  late String _facility = widget.record.text('facilityId');
  late String _status = widget.record.status;
  late String _responsible = widget.record.text('responsibleUserId');

  TextEditingController _controller(String field) =>
      TextEditingController(text: widget.record.text(field));

  @override
  void dispose() {
    for (final controller in [
      _name,
      _category,
      _storageUnit,
      _location,
      _inspection,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// The facilities of the company of the equipment. The server rejects those of
  /// another one, which only the platform administrator receives.
  List<DataRecord> get _facilities {
    final company = widget.record.text('organizationId');
    return [
      for (final facility in widget.workspace.of(RecordCollection.facilities))
        if (company.isEmpty || facility.text('organizationId') == company)
          facility,
    ];
  }

  List<DataRecord> get _candidates => responsibleCandidates(
    widget.workspace.of(RecordCollection.users),
    _facility,
  );

  PreparedChange _prepare() {
    final manager = widget.workspace.user.isManager;
    final changes = AssetChanges(
      name: _name.text.trim(),
      category: _category.text.trim(),
      storageUnit: _storageUnit.text.trim(),
      location: _location.text.trim(),
      facilityId: _facility,
      status: _status,
      lastInspection: _inspection.text.trim(),
      assignment: manager
          ? (userId: _responsible.isEmpty ? null : _responsible)
          : null,
    );
    final problem = checkAssetChanges(changes);
    if (problem != null) return InvalidInput(problem);
    if (manager &&
        _responsible.isNotEmpty &&
        !_candidates.any((employee) => employee.id == _responsible)) {
      return const InvalidInput(InputProblem.responsibleNotAllowed);
    }
    final id = widget.record.id;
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
        EditorField(
          controller: _name,
          label: t('Asset name', 'Nombre del equipo'),
        ),
        EditorField(controller: _category, label: t('Category', 'Categoría')),
        EditorField(
          controller: _storageUnit,
          label: t('Storage unit', 'Unidad de almacenamiento'),
        ),
        EditorField(controller: _location, label: t('Location', 'Ubicación')),
        EditorField(
          controller: _inspection,
          label: t(
            'Last inspection (YYYY-MM-DD)',
            'Última inspección (AAAA-MM-DD)',
          ),
          keyboardType: TextInputType.datetime,
        ),
        ChoiceField(
          label: t('Facility', 'Sede'),
          value: _facility,
          choices: {
            for (final facility in _facilities)
              facility.id: facility.text('name'),
          },
          onChanged: (value) => setState(() => _facility = value),
        ),
        ChoiceField(
          label: t('Status', 'Estado'),
          value: _status,
          choices: {
            for (final status in assetStatuses) status: statusLabel(status, t),
          },
          onChanged: (value) => setState(() => _status = value),
        ),
        if (widget.workspace.user.isManager)
          ChoiceField(
            label: t('Responsible employee', 'Empleado responsable'),
            value: _responsible,
            choices: {
              '': t('Unassigned', 'Sin asignar'),
              for (final employee in _candidates)
                employee.id: employee.text('fullName'),
            },
            onChanged: (value) => setState(() => _responsible = value),
          ),
      ],
    );
  }
}
