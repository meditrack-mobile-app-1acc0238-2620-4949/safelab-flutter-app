/// A change offered on a record.
sealed class RecordAction {
  const RecordAction({required this.labelEn, required this.labelEs});

  final String labelEn;
  final String labelEs;
}

/// Sent as soon as it is chosen. Running [send] only sends the request: the app
/// loads the data again afterwards.
final class SendAction extends RecordAction {
  const SendAction({
    required super.labelEn,
    required super.labelEs,
    required this.send,
  });

  final Future<void> Function() send;
}

/// Opens a dialog that asks for more before sending anything.
final class OpenAction extends RecordAction {
  const OpenAction({
    required super.labelEn,
    required super.labelEs,
    required this.open,
  });

  final void Function() open;
}

/// Sends a change and returns whether the server saved it. A failure is never
/// thrown: it is given to [onFailure] or, without it, shown to the user.
typedef SubmitChange =
    Future<bool> Function(
      Future<void> Function() send, {
      void Function(Object error)? onFailure,
    });
