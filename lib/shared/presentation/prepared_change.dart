import '../domain/input_problem.dart';

/// What a form asks to do with what the user typed.
sealed class PreparedChange {
  const PreparedChange();
}

/// It cannot be sent.
final class InvalidInput extends PreparedChange {
  const InvalidInput(this.problem);

  final InputProblem problem;
}

final class ReadyChange extends PreparedChange {
  const ReadyChange(this.send, {this.followUp});

  final Future<void> Function() send;

  /// A second request, sent only after the first one was saved.
  final Future<void> Function()? followUp;
}
