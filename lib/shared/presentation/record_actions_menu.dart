import 'package:flutter/material.dart';

import '../../app/app_theme.dart';
import 'error_messages.dart';
import 'record_action.dart';

/// "Actions" button of a record. The menu belongs to the navigator, so that the
/// back button closes it first.
class RecordActionsMenu extends StatelessWidget {
  const RecordActionsMenu({
    super.key,
    required this.recordTitle,
    required this.actions,
    required this.t,
    required this.onSubmit,
  });
  final String recordTitle;
  final List<RecordAction> actions;
  final Translate t;

  /// `null` while another change is being sent.
  final SubmitChange? onSubmit;

  @override
  Widget build(BuildContext context) {
    final submit = onSubmit;
    return PopupMenuButton<RecordAction>(
      enabled: submit != null,
      tooltip: t('Actions for $recordTitle', 'Acciones de $recordTitle'),
      position: PopupMenuPosition.under,
      onSelected: (action) {
        switch (action) {
          case SendAction(:final send):
            submit?.call(send);
          case OpenAction(:final open):
            open();
        }
      },
      itemBuilder: (context) => [
        for (final action in actions)
          PopupMenuItem(
            value: action,
            child: Text(t(action.labelEn, action.labelEs)),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            t('Actions', 'Acciones'),
            style: TextStyle(
              color: submit == null
                  ? Theme.of(context).disabledColor
                  : accentColor(context),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
