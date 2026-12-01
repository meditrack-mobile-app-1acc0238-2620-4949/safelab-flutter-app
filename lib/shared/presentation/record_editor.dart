import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import 'error_messages.dart';
import 'input_messages.dart';
import 'prepared_change.dart';
import 'record_action.dart';

/// Dialog that edits a record. It stays open, with what was typed, until the
/// server saves it or the user leaves.
class RecordEditor extends StatefulWidget {
  const RecordEditor({
    super.key,
    required this.state,
    required this.fields,
    required this.prepare,
    required this.onSave,
    required this.onClose,
    this.followUpFailureEn = '',
    this.followUpFailureEs = '',
  });
  final SafeLabState state;
  final List<Widget> fields;
  final PreparedChange Function() prepare;

  /// `null` while nothing can be sent, for example without connection.
  final SubmitChange? onSave;
  final VoidCallback onClose;

  /// Says that only the first of two requests was saved.
  final String followUpFailureEn;
  final String followUpFailureEs;

  @override
  State<RecordEditor> createState() => _RecordEditorState();
}

class _RecordEditorState extends State<RecordEditor> {
  bool _saving = false;
  PreparedChange? _invalid;
  Object? _failure;

  /// Whether only the first of two requests was saved.
  bool _partial = false;

  Future<void> _save() async {
    final save = widget.onSave;
    if (_saving || save == null) return;
    final change = widget.prepare();
    if (change is! ReadyChange) {
      setState(() {
        _invalid = change;
        _failure = null;
        _partial = false;
      });
      return;
    }
    setState(() {
      _saving = true;
      _invalid = null;
      _failure = null;
      _partial = false;
    });
    void onFailure(Object error) => _failure = error;
    var saved = await save(change.send, onFailure: onFailure);
    final followUp = change.followUp;
    if (saved && followUp != null) {
      if (!mounted) return;
      // There may be no way to send it any more, for example without
      // connection.
      final next = widget.onSave;
      saved = next != null && await next(followUp, onFailure: onFailure);
      _partial = !saved;
    }
    if (!mounted) return;
    if (saved) {
      widget.onClose();
    } else {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.state.t;
    final invalid = _invalid;
    final failure = _failure;
    final messages = [
      if (invalid is InvalidInput) describeProblem(invalid.problem, t),
      if (_partial) t(widget.followUpFailureEn, widget.followUpFailureEs),
      if (failure != null) describeFailedChange(failure, t),
      if (widget.onSave == null && !_saving)
        t(
          'No connection: changes cannot be saved.',
          'Sin conexión: no se pueden guardar cambios.',
        ),
    ];
    // While saving, neither the back button nor a tap outside closes it.
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        title: Text(t('Edit record', 'Editar registro')),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                ExcludeFocus(
                  excluding: _saving,
                  child: IgnorePointer(
                    ignoring: _saving,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: widget.fields,
                    ),
                  ),
                ),
                if (messages.isNotEmpty)
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      messages.join(' '),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : widget.onClose,
            child: Text(t('Cancel', 'Cancelar')),
          ),
          TextButton(
            key: const Key('saveEdit'),
            onPressed: _saving || widget.onSave == null ? null : _save,
            child: Text(
              _saving ? t('Saving...', 'Guardando...') : t('Save', 'Guardar'),
            ),
          ),
        ],
      ),
    );
  }
}

/// A text field of a [RecordEditor].
class EditorField extends StatelessWidget {
  const EditorField({
    super.key,
    required this.controller,
    required this.label,
    this.keyboardType,
  });
  final TextEditingController controller;
  final String label;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    decoration: InputDecoration(labelText: label),
  );
}

/// A list of options of a [RecordEditor].
class ChoiceField extends StatelessWidget {
  const ChoiceField({
    super.key,
    required this.label,
    required this.value,
    required this.choices,
    required this.onChanged,
  });
  final String label;
  final String value;

  /// Values and their names.
  final Map<String, String> choices;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(labelText: label),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        isExpanded: true,
        // Lets large text use more than one line.
        itemHeight: null,
        items: [
          for (final MapEntry(key: option, value: name) in {
            ...choices,
            // The current value stays selectable even if it is not offered.
            if (!choices.containsKey(value)) value: value.isEmpty ? '—' : value,
          }.entries)
            DropdownMenuItem(value: option, child: Text(name)),
        ],
        onChanged: (chosen) {
          if (chosen != null) onChanged(chosen);
        },
      ),
    ),
  );
}
