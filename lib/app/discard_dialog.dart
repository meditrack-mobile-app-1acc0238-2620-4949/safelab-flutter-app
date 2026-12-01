import 'package:flutter/material.dart';

import 'app_state.dart';

/// Asks before unsaved changes are lost.
class DiscardDialog extends StatelessWidget {
  const DiscardDialog({
    super.key,
    required this.state,
    required this.leaving,
    required this.onDiscard,
    required this.onKeep,
  });
  final SafeLabState state;

  /// Whether discarding also leaves the screen.
  final bool leaving;
  final VoidCallback onDiscard;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
    return AlertDialog(
      title: Text(
        leaving
            ? t('Leave without saving?', '¿Salir sin guardar?')
            : t('Discard changes?', '¿Descartar cambios?'),
      ),
      content: Text(
        t(
          'Your unsaved access changes will be discarded.',
          'Se descartarán los cambios de acceso sin guardar.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: onKeep,
          child: Text(t('Keep editing', 'Seguir editando')),
        ),
        TextButton(
          key: const Key('confirmDiscard'),
          onPressed: onDiscard,
          child: Text(
            leaving
                ? t('Discard and leave', 'Descartar y salir')
                : t('Discard', 'Descartar'),
          ),
        ),
      ],
    );
  }
}
