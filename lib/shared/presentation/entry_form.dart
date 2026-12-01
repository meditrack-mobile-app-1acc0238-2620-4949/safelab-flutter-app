import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import 'entry_option.dart';
import 'input_messages.dart';

/// Button and fields to add a record below a list, as in the Android app.
class EntryForm extends StatelessWidget {
  const EntryForm({
    super.key,
    required this.state,
    required this.option,
    required this.draft,
    required this.onToggle,
    required this.onCancel,
    required this.onAssign,
    required this.onSave,
  });
  final SafeLabState state;
  final EntryOption option;
  final EntryDraft draft;
  final VoidCallback onToggle;
  final VoidCallback onCancel;
  final ValueChanged<String?> onAssign;

  /// `null` while a change is being sent.
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
    final assignees = option.assignees;
    final problem = draft.problem;
    final sending = onSave == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        const SizedBox.shrink(),
        OutlinedButton(
          key: const Key('addRecord'),
          onPressed: onToggle,
          child: Text(t(option.titleEn, option.titleEs)),
        ),
        if (draft.open) ...[
          TextField(
            key: const Key('entryName'),
            controller: draft.name,
            readOnly: sending,
            decoration: InputDecoration(
              labelText: t('Name or title', 'Nombre o título'),
            ),
          ),
          TextField(
            key: const Key('entryNote'),
            controller: draft.note,
            readOnly: sending,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: t(
                'Description or notes',
                'Descripción u observaciones',
              ),
            ),
          ),
          if (assignees != null) ...[
            Text(
              t('Responsible employee', 'Empleado responsable'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(t('Unassigned', 'Sin asignar')),
                  selected: draft.assigneeId == null,
                  onSelected: sending ? null : (_) => onAssign(null),
                ),
                for (final employee in assignees)
                  ChoiceChip(
                    label: Text(employee.text('fullName')),
                    selected: draft.assigneeId == employee.id,
                    onSelected: sending ? null : (_) => onAssign(employee.id),
                  ),
              ],
            ),
          ],
          if (problem != null)
            Semantics(
              liveRegion: true,
              child: Text(
                describeProblem(problem, t),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          FilledButton(
            key: const Key('saveEntry'),
            onPressed: onSave,
            child: Text(t('Save', 'Guardar')),
          ),
          TextButton(
            onPressed: sending ? null : onCancel,
            child: Text(t('Cancel', 'Cancelar')),
          ),
        ],
        if (draft.saved)
          Semantics(
            liveRegion: true,
            child: Text(
              t('Record saved', 'Registro guardado'),
              style: TextStyle(color: accentColor(context)),
            ),
          ),
      ],
    );
  }
}
