/// A change offered on a record. Running it only sends the request: the app
/// loads the data again afterwards.
class RecordAction {
  const RecordAction({
    required this.labelEn,
    required this.labelEs,
    required this.send,
  });

  final String labelEn;
  final String labelEs;
  final Future<void> Function() send;
}

/// Sends a change and returns whether the server saved it. It reports failures
/// to the user and never throws them.
typedef SubmitChange = Future<bool> Function(Future<void> Function() send);
