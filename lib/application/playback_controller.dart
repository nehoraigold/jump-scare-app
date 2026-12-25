import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_alert.dart';
import 'package:jump_scare_app/domain/jump_scare_schedule.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/domain/playback_clock.dart';
import 'package:jump_scare_app/domain/playback_range.dart';
import 'package:jump_scare_app/domain/scare_countdown.dart';

/// Lets a jump scare at 0:00:00 fire on the very first tick.
const _beforeStart = Duration(microseconds: -1);

/// Runs playback of the selected movie and alerts at each jump scare.
///
/// Owns the [PlaybackClock] it receives and disposes it.
class PlaybackController extends ChangeNotifier {
  PlaybackController({
    required this._selection,
    required this._clock,
    required this._alert,
  }) {
    _selection.addListener(_onSelectionChanged);
    _ticks = _clock.ticks.listen(_onTick);
    _onSelectionChanged();
  }

  final ValueListenable<Movie?> _selection;
  final PlaybackClock _clock;
  final JumpScareAlert _alert;
  late final StreamSubscription<Duration> _ticks;

  Movie? _movie;
  JumpScareSchedule _schedule = JumpScareSchedule.empty;
  PlaybackRange _range = PlaybackRange.empty;
  Duration _checkedUntil = _beforeStart;
  bool _hasStarted = false;

  Duration get elapsed => Duration(seconds: _clock.elapsed.inSeconds);

  bool get isPlaying => _clock.isRunning;

  bool get hasStarted => _hasStarted;

  JumpScare? get nextJumpScare => _schedule.nextAfter(_checkedUntil);

  /// Null when no jump scare is left.
  ScareCountdown? get countdown {
    final next = nextJumpScare;
    if (next == null) return null;
    return ScareCountdown.until(next.time, elapsed: _clock.elapsed);
  }

  /// Whole seconds, like [elapsed], so the bar moves with the elapsed display.
  double get progress => _schedule.progressAt(elapsed);

  void start() {
    if (_movie == null || _clock.isRunning) return;
    _clock.start();
    _hasStarted = true;
    notifyListeners();
  }

  void pause() {
    if (!_clock.isRunning) return;
    _clock.pause();
    notifyListeners();
  }

  void toggle() => isPlaying ? pause() : start();

  // Whole seconds, so a button's state matches the time on screen.
  bool get canMoveBack => _hasStarted && _range.canMoveBack(elapsed);

  bool get canMoveForward => _hasStarted && _range.canMoveForward(elapsed);

  /// Moves playback by [offset], clamped to the movie, keeping [isPlaying].
  /// Scares at or before the new position never alert; scares after it alert
  /// once when reached. Does nothing if that direction isn't allowed.
  void adjustBy(Duration offset) {
    final isAllowed = offset.isNegative ? canMoveBack : canMoveForward;
    if (!isAllowed) return;
    final target = _range.shift(_clock.elapsed, offset);
    _clock.seekTo(target);
    _checkedUntil = target;
    notifyListeners();
  }

  // Null means no movie has been opened yet. Going Back leaves the selection
  // as it was, so a viewer browsing the list mid-movie still gets warned.
  void _onSelectionChanged() {
    final movie = _selection.value;
    if (movie == null || identical(movie, _movie)) return;
    _movie = movie;
    _clock.reset();
    _schedule = JumpScareSchedule(movie.jumpScares);
    _range = PlaybackRange(end: _schedule.end);
    _checkedUntil = _beforeStart;
    _hasStarted = false;
    notifyListeners();
  }

  void _onTick(Duration _) {
    final now = _clock.elapsed;
    final due = _schedule.dueBetween(after: _checkedUntil, upTo: now);
    final secondChanged = now.inSeconds != _checkedUntil.inSeconds;
    _checkedUntil = now;
    if (due.isNotEmpty) _alert.warn(due.last);
    if (due.isNotEmpty || secondChanged) notifyListeners();
  }

  @override
  void dispose() {
    _selection.removeListener(_onSelectionChanged);
    unawaited(_ticks.cancel());
    unawaited(_clock.dispose());
    super.dispose();
  }
}
