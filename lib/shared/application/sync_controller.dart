import 'dart:async';

/// Loads the data of a session again while the app is in use: when asked, and
/// every [interval] in the foreground. There is at most one load at a time.
///
/// Plain Dart. Its owner calls [resume] and [pause] as the app moves between
/// foreground and background, and [dispose] when the session ends.
class SyncController {
  SyncController({
    required this._load,
    required this._onChanged,
    this.interval = const Duration(seconds: 15),
  });

  final Future<void> Function() _load;

  /// Called when [showsProgress] or [error] may have changed.
  final void Function() _onChanged;

  /// Pause between the end of a load and the next automatic one.
  final Duration interval;

  Timer? _timer;
  Future<void>? _running;
  bool _foreground = false;
  bool _disposed = false;
  bool _showsProgress = false;
  Exception? _error;

  /// Whether a load that the user should notice is on its way.
  bool get showsProgress => _showsProgress;

  /// Why the last load failed, or `null` if it succeeded.
  Exception? get error => _error;

  /// Starts the automatic loads, for data that has just been loaded.
  void start() {
    _foreground = true;
    _schedule();
  }

  /// The app is in use again: loads at once.
  Future<void> resume() {
    _foreground = true;
    return refresh();
  }

  /// The app is in the background: nothing else is requested.
  void pause() {
    _foreground = false;
    _timer?.cancel();
  }

  /// Loads now, or joins the load already on its way.
  Future<void> refresh({bool showProgress = true}) {
    if (_disposed || !_foreground) return Future.value();
    if (showProgress && !_showsProgress) {
      _showsProgress = true;
      _onChanged();
    }
    return _running ??= _start();
  }

  /// Loads data that reflects a change just saved, and returns whether it could.
  ///
  /// A load already on its way started before the change, so it proves nothing:
  /// it is waited for and a new one follows, even if the app left the
  /// foreground meanwhile.
  Future<bool> refreshAfterWrite() async {
    final earlier = _running;
    if (earlier != null) await earlier;
    if (_disposed) return false;
    if (!_showsProgress) {
      _showsProgress = true;
      _onChanged();
    }
    // Any load running now started after the change.
    await (_running ??= _start());
    return !_disposed && _error == null;
  }

  // `whenComplete` runs later even if the load ends at once.
  Future<void> _start() => _run().whenComplete(_finish);

  void dispose() {
    _disposed = true;
    _timer?.cancel();
  }

  Future<void> _run() async {
    _timer?.cancel();
    try {
      await _load();
      _error = null;
    } on Exception catch (error) {
      _error = error;
    }
  }

  void _finish() {
    _running = null;
    _showsProgress = false;
    if (_disposed) return;
    _schedule();
    _onChanged();
  }

  void _schedule() {
    _timer?.cancel();
    if (_disposed || !_foreground) return;
    _timer = Timer(interval, () => refresh(showProgress: false));
  }
}
