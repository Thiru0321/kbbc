class TapDebouncer {
  bool _isBusy = false;
  DateTime? _busyStartTime;
  final Duration timeout = const Duration(seconds: 10);

  Future<void> run(Future<void> Function() action) async {
    // Check if stuck for too long
    if (_isBusy) {
      if (_busyStartTime != null) {
        final elapsed = DateTime.now().difference(_busyStartTime!);
        if (elapsed > timeout) {
          // Force reset if stuck for more than timeout duration
          _isBusy = false;
          _busyStartTime = null;
        } else {
          return; // Still legitimately busy
        }
      } else {
        return;
      }
    }

    _isBusy = true;
    _busyStartTime = DateTime.now();
    try {
      await action();
    } finally {
      _isBusy = false;
      _busyStartTime = null;
    }
  }

  /// Reset the debouncer state (useful when widget is disposed or app lifecycle changes)
  void reset() {
    _isBusy = false;
    _busyStartTime = null;
  }
}
