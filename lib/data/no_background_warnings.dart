import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/domain/background_warning_permission.dart';
import 'package:scaredy_cat/domain/background_warning_scheduler.dart';

/// Background warnings where the platform has none (web and desktop):
/// always unsupported, and scheduling does nothing.
class NoBackgroundWarnings
    implements BackgroundWarningPermission, BackgroundWarningScheduler {
  const NoBackgroundWarnings();

  @override
  Future<BackgroundWarningAccess> check() async =>
      BackgroundWarningAccess.unsupported;

  @override
  Future<BackgroundWarningAccess> request() async =>
      BackgroundWarningAccess.unsupported;

  @override
  void scheduleAt(List<DateTime> times) {}

  @override
  void cancelAll() {}
}
