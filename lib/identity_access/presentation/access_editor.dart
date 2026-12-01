import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';
import '../../shared/presentation/record_action.dart';
import '../../shared/presentation/role_names.dart';
import '../../shared/widgets/safelab_widgets.dart';
import '../application/administration_gateway.dart';
import '../domain/organization_staff.dart';
import '../domain/permission_catalog.dart';
import 'access_draft.dart';
import 'permission_labels.dart';

/// Permissions and assigned resources of one employee. Nothing is sent until the
/// manager saves.
class AccessEditor extends StatefulWidget {
  const AccessEditor({
    super.key,
    required this.state,
    required this.workspace,
    required this.employee,
    required this.draft,
    required this.gateway,
    required this.onSave,
    required this.onClose,
    required this.onDiscard,
    required this.onDraftChanged,
  });
  final SafeLabState state;
  final Workspace workspace;
  final DataRecord employee;
  final AccessDraft draft;
  final AdministrationGateway gateway;

  /// `null` while nothing can be sent.
  final SubmitChange? onSave;

  /// Asks to go back to the employees.
  final VoidCallback onClose;

  /// Asks to undo the unsaved permissions.
  final VoidCallback onDiscard;

  /// Rebuilds whoever owns the draft.
  final VoidCallback onDraftChanged;

  @override
  State<AccessEditor> createState() => _AccessEditorState();
}

class _AccessEditorState extends State<AccessEditor> {
  bool _showResources = false;

  /// While saving, the choices cannot change under what was sent.
  bool _saving = false;
  String _permissionsNotice = '';
  String _resourcesNotice = '';

  AccessDraft get _draft => widget.draft;

  void _choosePermissions(Set<String> chosen) {
    _draft.permissions = chosen;
    if (!_draft.permissionsChanged(widget.employee, widget.workspace)) {
      _draft.permissions = null;
    }
    _permissionsNotice = '';
    widget.onDraftChanged();
  }

  void _chooseResources(Set<String> chosen) {
    _draft.resources = chosen;
    if (!_draft.resourcesChanged(widget.employee)) _draft.resources = null;
    _resourcesNotice = '';
    widget.onDraftChanged();
  }

  Future<void> _savePermissions() async {
    final save = widget.onSave;
    final chosen = _draft.permissions;
    if (save == null || chosen == null) return;
    final employeeId = widget.employee.id;
    final organizationId = widget.workspace.user.organizationId;
    final ordered = [
      for (final permission in allPermissions)
        if (chosen.contains(permission)) permission,
    ];
    setState(() => _saving = true);
    final saved = await save(
      () => widget.gateway.setPermissions(organizationId, employeeId, ordered),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved || _draft.employeeId != employeeId) return;
    // The list may not have been updated yet: what was sent is what is saved.
    _draft
      ..savedPermissions = chosen
      ..permissions = null;
    _permissionsNotice = widget.state.t('Changes saved', 'Cambios guardados');
    widget.onDraftChanged();
  }

  Future<void> _saveResources(Set<String> offered) async {
    final save = widget.onSave;
    if (save == null) return;
    final employeeId = widget.employee.id;
    final organizationId = widget.workspace.user.organizationId;
    final facilities = assignedFacilities(widget.employee);
    final chosen = _draft.resources ?? _draft.currentResources(widget.employee);
    // As in Android, only what is listed is sent.
    final selected = [
      for (final id in offered)
        if (chosen.contains(id)) id,
    ];
    setState(() => _saving = true);
    final saved = await save(
      () => widget.gateway.setAssignments(
        organizationId,
        employeeId,
        facilityIds: facilities,
        resourceIds: selected,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved || _draft.employeeId != employeeId) return;
    _draft
      ..savedResources = selected.toSet()
      ..resources = null;
    _resourcesNotice = widget.state.t(
      'Assignments saved',
      'Asignaciones guardadas',
    );
    widget.onDraftChanged();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.state.t;
    final employee = widget.employee;
    final workspace = widget.workspace;
    final role = employee.text('role');
    final grantable = grantableRolePermissions[role] ?? const <String>{};
    final current = _draft.currentPermissions(employee, workspace);
    final chosen = _draft.permissions ?? current;
    final dirty = _draft.permissionsChanged(employee, workspace);
    final resources = [
      ...workspace.of(RecordCollection.assets),
      ...workspace.of(RecordCollection.sensors),
    ];
    final assigned = _draft.resources ?? _draft.currentResources(employee);
    final canSave = widget.onSave != null && !_saving;

    return ScreenBody(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.onClose,
            icon: const Icon(Icons.arrow_back, size: 18),
            label: Text(t('Back to employees', 'Volver a empleados')),
          ),
        ),
        HeroPanel(
          title: t('Employee permissions', 'Permisos del empleado'),
          subtitle: t(
            'Review access before saving any changes.',
            'Revisa los accesos antes de guardar los cambios.',
          ),
        ),
        const SizedBox(height: 17),
        Text(
          employee.text('fullName'),
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
        ),
        Text(roleName(role, t), style: TextStyle(color: mutedColor(context))),
        for (final MapEntry(key: group, value: permissions)
            in permissionGroups.entries) ...[
          const Divider(height: 25),
          Semantics(
            header: true,
            child: Text(
              permissionGroupName(group, t),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          for (final permission in permissions)
            SwitchListTile(
              key: Key('permission-$permission'),
              contentPadding: EdgeInsets.zero,
              title: Text(permissionTexts(permission, t).$1),
              subtitle: Text(permissionTexts(permission, t).$2),
              value: chosen.contains(permission),
              onChanged: grantable.contains(permission) && !_saving
                  ? (value) => _choosePermissions(
                      value
                          ? {...chosen, permission}
                          : chosen.difference({permission}),
                    )
                  : null,
            ),
        ],
        const SizedBox(height: 11),
        if (dirty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                t('Unsaved changes', 'Cambios sin guardar'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: _saving
                  ? null
                  : () => _choosePermissions({
                      ...defaultRolePermissions[role] ?? const <String>{},
                    }),
              child: Text(t('Defaults', 'Restablecer')),
            ),
            OutlinedButton(
              onPressed: dirty && !_saving ? widget.onDiscard : null,
              child: Text(t('Cancel', 'Cancelar')),
            ),
            FilledButton(
              key: const Key('savePermissions'),
              onPressed: dirty && canSave ? _savePermissions : null,
              child: Text(t('Save', 'Guardar')),
            ),
          ],
        ),
        if (_permissionsNotice.isNotEmpty) _Notice(_permissionsNotice),
        const SizedBox(height: 17),
        OutlinedButton.icon(
          onPressed: () => setState(() => _showResources = !_showResources),
          icon: Icon(
            _showResources ? Icons.expand_less : Icons.expand_more,
            size: 20,
          ),
          label: Text(
            t('Assigned equipment and sensors', 'Equipos y sensores asignados'),
          ),
        ),
        if (_showResources) ...[
          for (final resource in resources)
            CheckboxListTile(
              key: Key('resource-${resource.id}'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(nameTitle(resource)),
              value: assigned.contains(resource.id),
              onChanged: _saving
                  ? null
                  : (value) => _chooseResources(
                      value ?? false
                          ? {...assigned, resource.id}
                          : assigned.difference({resource.id}),
                    ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('saveAssignments'),
            onPressed: canSave
                ? () => _saveResources({
                    for (final resource in resources) resource.id,
                  })
                : null,
            child: Text(t('Save assignments', 'Guardar asignaciones')),
          ),
          if (_resourcesNotice.isNotEmpty) _Notice(_resourcesNotice),
        ],
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Semantics(
      liveRegion: true,
      child: Text(text, style: TextStyle(color: accentColor(context))),
    ),
  );
}
