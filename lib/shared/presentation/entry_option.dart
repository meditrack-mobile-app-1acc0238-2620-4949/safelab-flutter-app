import 'package:flutter/widgets.dart';

import '../domain/data_record.dart';
import '../domain/input_problem.dart';
import 'prepared_change.dart';

/// What can be added from a screen.
class EntryOption {
  const EntryOption({
    required this.titleEn,
    required this.titleEs,
    required this.prepare,
    this.assignees,
  });

  /// Text of the button that opens the form.
  final String titleEn;
  final String titleEs;

  /// The employees who can be made responsible, or `null` if the form does not
  /// ask for one.
  final List<DataRecord>? assignees;

  /// Checks the fields, already trimmed.
  final PreparedChange Function(String name, String note, String? assigneeId)
  prepare;
}

/// The unsaved fields of the form. The screen holds them, so that updates of the
/// data and scrolling keep them.
class EntryDraft {
  final name = TextEditingController();
  final note = TextEditingController();
  bool open = false;
  String? assigneeId;
  InputProblem? problem;

  /// Whether the last entry was saved.
  bool saved = false;

  /// Empties the form and closes it.
  void clear() {
    name.clear();
    note.clear();
    open = false;
    assigneeId = null;
    problem = null;
  }

  void dispose() {
    name.dispose();
    note.dispose();
  }
}
