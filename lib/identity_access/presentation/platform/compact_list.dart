import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../shared/domain/data_record.dart';
import '../../../shared/presentation/collection_view.dart';
import '../../../shared/presentation/record_list.dart';
import '../../../shared/widgets/safelab_widgets.dart';

/// The first records of a list, with the way to see all of them.
class CompactList extends StatelessWidget {
  const CompactList({
    super.key,
    required this.state,
    required this.view,
    required this.records,
    required this.onOpenRecord,
    required this.onViewAll,
    this.title,
  });
  final SafeLabState state;
  final CollectionView view;
  final List<DataRecord> records;
  final void Function(CollectionView view, DataRecord record) onOpenRecord;
  final VoidCallback onViewAll;

  /// Replaces the name of the list.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final name = title ?? state.t(view.titleEn, view.titleEs);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(
          name,
          trailing: TextButton(
            key: Key('viewAll-${view.collection.name}'),
            onPressed: onViewAll,
            child: Text(
              state.t('View all', 'Ver todos'),
              semanticsLabel: '${state.t('View all', 'Ver todos')}: $name',
            ),
          ),
        ),
        RecordRows(
          state: state,
          view: view,
          records: records,
          limit: 4,
          onOpenRecord: (record) => onOpenRecord(view, record),
        ),
      ],
    );
  }
}
