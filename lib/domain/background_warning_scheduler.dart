/// Buzzes the phone at set wall-clock times, even with the app hidden.
///
/// It takes times only, never a jump scare, so no scare data can reach a
/// notification.
abstract interface class BackgroundWarningScheduler {
  /// Replaces every pending warning with one at each of [times]. Fire and
  /// forget: calls take effect in the order they were made, and a failure is
  /// reported and turns background warnings off for the rest of the session.
  /// It never throws.
  void scheduleAt(List<DateTime> times);

  /// Cancels every pending warning. Fire and forget, like [scheduleAt].
  void cancelAll();
}
