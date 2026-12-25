/// Where playback may be moved to: from zero to [end].
final class PlaybackRange {
  const PlaybackRange({required this.end});

  static const empty = PlaybackRange(end: Duration.zero);

  final Duration end;

  bool canMoveBack(Duration position) => position > Duration.zero;

  bool canMoveForward(Duration position) => position < end;

  /// [position] moved by [offset], clamped to zero..[end].
  Duration shift(Duration position, Duration offset) {
    final target = position + offset;
    if (target < Duration.zero) return Duration.zero;
    if (target > end) return end;
    return target;
  }
}
