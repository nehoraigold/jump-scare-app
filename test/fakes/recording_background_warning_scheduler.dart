import 'package:scaredy_cat/domain/background_warning_scheduler.dart';

/// One call to a [BackgroundWarningScheduler]: a list of times for
/// `scheduleAt`, or null for `cancelAll`.
typedef SchedulerCall = List<DateTime>?;

/// Records every call, in order, and keeps what would be pending.
class RecordingBackgroundWarningScheduler
    implements BackgroundWarningScheduler {
  final calls = <SchedulerCall>[];

  /// The times the last call left pending.
  List<DateTime> get pending => calls.lastOrNull ?? const [];

  Iterable<List<DateTime>> get scheduled => calls.nonNulls;

  int get cancelCount => calls.where((call) => call == null).length;

  @override
  void scheduleAt(List<DateTime> times) => calls.add(List.of(times));

  @override
  void cancelAll() => calls.add(null);
}
