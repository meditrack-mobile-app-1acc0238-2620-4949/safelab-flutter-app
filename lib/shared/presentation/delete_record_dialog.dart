import 'package:flutter/material.dart';

import '../../app/app_state.dart';

/// Asks before deleting a record.
class DeleteRecordDialog extends StatelessWidget {
  const DeleteRecordDialog({
    super.key,
    required this.state,
    required this.recordTitle,
    required this.onConfirm,
    required this.onCancel,
  });
  final SafeLabState state;
  final String recordTitle;

  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
    return AlertDialog(
      title: Text(t('Delete record?', '¿Eliminar registro?')),
      content: SingleChildScrollView(
        child: Text(
          '$recordTitle — '
          '${t('This action is permanent. Linked resources may prevent deletion.', 'Esta acción es permanente. Recursos vinculados pueden impedir la eliminación.')}',
        ),
      ),
      actions: [
        TextButton(onPressed: onCancel, child: Text(t('Cancel', 'Cancelar'))),
        TextButton(
          key: const Key('confirmDelete'),
          onPressed: onConfirm,
          child: Text(t('Delete', 'Eliminar')),
        ),
      ],
    );
  }
}
