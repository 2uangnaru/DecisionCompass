import 'package:flutter/foundation.dart';

/// Local-only diagnostics for opt-in test builds. SDK messages, advertising
/// IDs, and profile or purchase data must never be passed here.
abstract final class AdDiagnostics {
  static const enabled = bool.fromEnvironment('ADS_DIAGNOSTICS');
  static final _elapsed = Stopwatch()..start();
  static final _entries = ValueNotifier<List<String>>(const []);
  static ValueListenable<List<String>> get entries => _entries;

  static void record(String event) {
    if (!enabled) return;
    final entry = '${_elapsed.elapsed.inSeconds}s  $event';
    final recent = _entries.value;
    _entries.value = List.unmodifiable([
      ...recent.skip(recent.length > 59 ? recent.length - 59 : 0),
      entry,
    ]);
    debugPrint('AstraCueAds $entry');
  }
}
