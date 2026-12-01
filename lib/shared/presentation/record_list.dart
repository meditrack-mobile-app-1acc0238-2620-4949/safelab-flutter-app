import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../domain/data_record.dart';
import '../widgets/safelab_widgets.dart';
import 'collection_view.dart';
import 'record_action.dart';
import 'record_actions_menu.dart';

/// Count and rows of a list of records.
class RecordRows extends StatelessWidget {
  const RecordRows({
    super.key,
    required this.state,
    required this.view,
    required this.records,
    required this.onOpenRecord,
    this.limit,
    this.actionsFor,
    this.onSubmit,
  });
  final SafeLabState state;
  final CollectionView view;

  /// Every matching record, even if [limit] shows only the first ones.
  final List<DataRecord> records;
  final ValueChanged<DataRecord> onOpenRecord;
  final int? limit;

  /// Changes offered on each record. `null` for read-only lists.
  final List<RecordAction> Function(DataRecord record)? actionsFor;

  /// `null` while another change is being sent.
  final SubmitChange? onSubmit;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          '${records.length} ${state.t('records', 'registros')}',
          style: TextStyle(color: mutedColor(context)),
        ),
      ),
      for (final record in records.take(limit ?? records.length))
        RecordCard(
          title: view.title(record),
          subtitle: view.describeRecord(record, state.t),
          status: _pill(record),
          actions: _menu(record),
          onTap: () => onOpenRecord(record),
        ),
      if (records.isEmpty)
        Text(
          state.t('No matching records', 'Sin registros coincidentes'),
          style: TextStyle(color: mutedColor(context)),
        ),
    ],
  );

  Widget? _menu(DataRecord record) {
    final actions = actionsFor?.call(record) ?? const [];
    return actions.isEmpty
        ? null
        : RecordActionsMenu(
            recordTitle: view.title(record),
            actions: actions,
            t: state.t,
            onSubmit: onSubmit,
          );
  }

  /// The status of the record or, without one, its connection.
  Widget? _pill(DataRecord record) {
    final value = record.status.trim().isNotEmpty
        ? record.status
        : record.text('connection');
    return value.trim().isEmpty
        ? null
        : StatusPill(value, collection: view.collection, t: state.t);
  }
}
