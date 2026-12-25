const _separator = ':';
const _minuteAndSecondWidth = 2;
const _padding = '0';

/// Formats [duration] as `h:mm:ss`.
///
/// Sub-second parts are truncated, and hours are not capped (`25:00:00`).
/// Throws [ArgumentError] for a negative duration, because the playback clock
/// never runs backwards and a negative value means a programming error.
String formatDuration(Duration duration) {
  if (duration.isNegative) {
    throw ArgumentError.value(duration, 'duration', 'must not be negative');
  }
  final minutes = duration.inMinutes.remainder(Duration.minutesPerHour);
  final seconds = duration.inSeconds.remainder(Duration.secondsPerMinute);
  return [
    '${duration.inHours}',
    _padded(minutes),
    _padded(seconds),
  ].join(_separator);
}

String _padded(int value) =>
    value.toString().padLeft(_minuteAndSecondWidth, _padding);
