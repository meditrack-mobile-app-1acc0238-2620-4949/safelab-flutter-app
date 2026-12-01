import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../shared/domain/data_record.dart';
import '../domain/remote_command.dart';
import 'remote_views.dart';

/// Confirmation of a command.
class RemoteCommandDialog extends StatefulWidget {
  const RemoteCommandDialog({
    super.key,
    required this.state,
    required this.actuator,
    required this.onConfirm,
    required this.onCancel,
  });
  final SafeLabState state;
  final DataRecord actuator;
  final ValueChanged<RemoteCommand> onConfirm;
  final VoidCallback onCancel;

  @override
  State<RemoteCommandDialog> createState() => _RemoteCommandDialogState();
}

class _RemoteCommandDialogState extends State<RemoteCommandDialog> {
  RemoteCommand _command = RemoteCommand.start;

  @override
  Widget build(BuildContext context) {
    final t = widget.state.t;
    return AlertDialog(
      title: Text(t('Simulate remote command?', '¿Simular comando remoto?')),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              actuatorsView.title(widget.actuator),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 7),
            Text(
              t(
                'This is a simulated API command, not a hardware action.',
                'Este es un comando simulado de API, no una acción sobre '
                    'equipos físicos.',
              ),
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 8,
              children: [
                for (final command in RemoteCommand.values)
                  ChoiceChip(
                    label: Text(command.apiName.toUpperCase()),
                    selected: command == _command,
                    onSelected: (_) => setState(() => _command = command),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onCancel,
          child: Text(t('Cancel', 'Cancelar')),
        ),
        TextButton(
          key: const Key('confirmCommand'),
          onPressed: () => widget.onConfirm(_command),
          child: Text(t('Confirm', 'Confirmar')),
        ),
      ],
    );
  }
}
