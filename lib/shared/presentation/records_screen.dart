import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../domain/data_record.dart';
import '../domain/records_csv.dart';
import '../domain/workspace.dart';
import '../widgets/safelab_widgets.dart';
import 'collection_view.dart';
import 'entry_form.dart';
import 'entry_option.dart';
import 'prepared_change.dart';
import 'record_action.dart';
import 'record_list.dart';
import 'status_labels.dart';

/// Whether [query] appears anywhere in the record, field names included, as in
/// the Android app.
bool matchesSearch(DataRecord record, String query) =>
    jsonEncode(record.fields).toLowerCase().contains(query.toLowerCase());

/// The lists of a tab or section, with search and status filter.
class RecordsScreen extends StatefulWidget {
  const RecordsScreen({
    super.key,
    required this.state,
    required this.workspace,
    required this.views,
    required this.onOpenRecord,
    required this.onChangeList,
    this.actionsFor,
    this.onSubmit,
    this.footer = const [],
    this.entry,
    this.heading,
    this.description,
  });
  final SafeLabState state;
  final Workspace workspace;

  /// At least one.
  final List<CollectionView> views;
  final void Function(CollectionView view, DataRecord record) onOpenRecord;

  /// Called when another of the [views] is chosen.
  final VoidCallback onChangeList;

  /// Changes offered on each record. `null` while nothing can be changed.
  final List<RecordAction> Function(CollectionView view, DataRecord record)?
  actionsFor;

  /// `null` while another change is being sent.
  final SubmitChange? onSubmit;

  /// Panels below the list.
  final List<Widget> footer;

  /// The form to add a record, or `null` if nothing can be added.
  final EntryOption? entry;

  /// Replace the text of the first panel.
  final String? heading;
  final String? description;

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  final _search = TextEditingController();
  final _draft = EntryDraft();
  int _selected = 0;

  /// `null` shows every status.
  String? _status;

  @override
  void dispose() {
    _search.dispose();
    _draft.dispose();
    super.dispose();
  }

  Future<void> _saveEntry(EntryOption entry) async {
    final submit = widget.onSubmit;
    if (submit == null) return;
    final change = entry.prepare(
      _draft.name.text.trim(),
      _draft.note.text.trim(),
      _draft.assigneeId,
    );
    setState(() {
      _draft.saved = false;
      _draft.problem = change is InvalidInput ? change.problem : null;
    });
    if (change is! ReadyChange) return;
    // A rejected entry is kept, to correct it and try again.
    if (!await submit(change.send) || !mounted) return;
    setState(() {
      _draft
        ..clear()
        ..saved = true;
    });
  }

  void _select(int index) {
    if (index == _selected) return;
    setState(() {
      _selected = index;
      _status = null;
      _search.clear();
    });
    widget.onChangeList();
  }

  /// Copies the CSV, since sharing a file would need native code.
  Future<void> _export(List<DataRecord> all, List<DataRecord> shown) async {
    final t = widget.state.t;
    final messenger = ScaffoldMessenger.of(context);
    var message = t(
      'CSV copied to the clipboard. Records: ${shown.length}',
      'CSV copiado al portapapeles. Registros: ${shown.length}',
    );
    try {
      await Clipboard.setData(
        ClipboardData(
          text: recordsCsv(
            all: all,
            shown: shown,
            columns: widget.views[_selected].csvColumns,
          ),
        ),
      );
    } on PlatformException {
      message = t('The CSV could not be copied.', 'No se pudo copiar el CSV.');
    }
    if (!mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final view = widget.views[_selected];
    final actionsFor = widget.actionsFor;
    final entry = widget.entry;
    final title = state.t(view.titleEn, view.titleEs);
    final all = widget.workspace.of(view.collection);
    final statuses = <String>{
      for (final record in all)
        if (record.status.trim().isNotEmpty) record.status,
    };
    final matches = [
      for (final record in all)
        if (matchesSearch(record, _search.text) &&
            (_status == null || record.status == _status))
          record,
    ];
    return ScreenBody(
      children: [
        HeroPanel(
          title: widget.heading ?? title,
          subtitle:
              widget.description ??
              state.t(
                'Records from your authorized facilities and equipment.',
                'Registros de las instalaciones y equipos autorizados.',
              ),
        ),
        const SizedBox(height: 17),
        if (widget.views.length > 1)
          for (final (index, other) in widget.views.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Semantics(
                selected: index == _selected,
                child: index == _selected
                    ? FilledButton(
                        onPressed: () {},
                        child: Text(state.t(other.titleEn, other.titleEs)),
                      )
                    : OutlinedButton(
                        onPressed: () => _select(index),
                        child: Text(state.t(other.titleEn, other.titleEs)),
                      ),
              ),
            ),
        SectionTitle(title),
        TextField(
          key: const Key('recordSearch'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: state.t('Search records', 'Buscar registros'),
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 10),
        // A chosen status stays available even if no record has it any more.
        if (view.filtersByStatus && (statuses.isNotEmpty || _status != null))
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _statusFilter(statuses),
          ),
        const SizedBox(height: 8),
        RecordRows(
          state: state,
          view: view,
          records: matches,
          onOpenRecord: (record) => widget.onOpenRecord(view, record),
          actionsFor: actionsFor == null
              ? null
              : (record) => actionsFor(view, record),
          onSubmit: widget.onSubmit,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            key: const Key('exportCsv'),
            onPressed: () => _export(all, matches),
            child: Text(state.t('Export CSV', 'Exportar CSV')),
          ),
        ),
        ...widget.footer,
        if (entry != null)
          EntryForm(
            state: state,
            option: entry,
            draft: _draft,
            onToggle: () => setState(() {
              _draft
                ..open = !_draft.open
                ..saved = false;
            }),
            onCancel: () => setState(() => _draft.open = false),
            onAssign: (id) => setState(() => _draft.assigneeId = id),
            onSave: widget.onSubmit == null ? null : () => _saveEntry(entry),
          ),
      ],
    );
  }

  /// A menu of the navigator, so that the back button closes it first.
  Widget _statusFilter(Set<String> statuses) {
    final state = widget.state;
    // An empty value means every status: `null` would read as "dismissed".
    String label(String status) =>
        status.isEmpty ? state.t('All', 'Todos') : statusLabel(status, state.t);
    return PopupMenuButton<String>(
      key: const Key('statusFilter'),
      tooltip: state.t('Filter by status', 'Filtrar por estado'),
      position: PopupMenuPosition.under,
      onSelected: (status) =>
          setState(() => _status = status.isEmpty ? null : status),
      itemBuilder: (context) => [
        for (final status in ['', ...statuses])
          PopupMenuItem(value: status, child: Text(label(status))),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                '${state.t('Status', 'Estado')}: ${label(_status ?? '')}',
                style: TextStyle(
                  color: accentColor(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down, color: accentColor(context)),
          ],
        ),
      ),
    );
  }
}
