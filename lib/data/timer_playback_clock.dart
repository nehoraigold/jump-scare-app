import 'dart:async';

import 'package:jump_scare_app/domain/playback_clock.dart';

const _defaultTickInterval = Duration(milliseconds: 250);

/// Measures time with a monotonic [Stopwatch], so elapsed time never drifts.
/// The periodic timer only announces the current value.
class TimerPlaybackClock implements PlaybackClock {
  TimerPlaybackClock({
    Stopwatch? stopwatch,
    this._tickInterval = _defaultTickInterval,
  }) : _stopwatch = stopwatch ?? Stopwatch();

  final Stopwatch _stopwatch;
  final Duration _tickInterval;
  final _ticks = StreamController<Duration>.broadcast();
  Timer? _timer;

  /// Seeking shifts the reading instead of touching the stopwatch, so time
  /// between seeks stays monotonic.
  Duration _offset = Duration.zero;

  @override
  Duration get elapsed => _stopwatch.elapsed + _offset;

  @override
  bool get isRunning => _stopwatch.isRunning;

  @override
  Stream<Duration> get ticks => _ticks.stream;

  @override
  void start() {
    if (isRunning) return;
    _stopwatch.start();
    _timer = Timer.periodic(_tickInterval, (_) => _ticks.add(elapsed));
  }

  @override
  void pause() {
    if (!isRunning) return;
    _stopwatch.stop();
    _cancelTimer();
  }

  @override
  void reset() {
    pause();
    _stopwatch.reset();
    _offset = Duration.zero;
  }

  @override
  void seekTo(Duration position) {
    if (position.isNegative) {
      throw ArgumentError.value(position, 'position', 'must not be negative');
    }
    _offset = position - _stopwatch.elapsed;
  }

  @override
  Future<void> dispose() {
    _cancelTimer();
    _stopwatch.stop();
    return _ticks.close();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }
}
