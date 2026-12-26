import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:scaredy_cat/data/jump_scare_notification.dart';
import 'package:scaredy_cat/data/local_notification_permissions.dart';
import 'package:scaredy_cat/data/report_platform_failure.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/domain/background_warning_permission.dart';
import 'package:scaredy_cat/domain/background_warning_scheduler.dart';
import 'package:timezone/timezone.dart' as tz;

/// Background warnings as scheduled local notifications: the only code that
/// calls the notification plugin.
///
/// Calls run one at a time, in the order they were made. The first failure
/// is reported and turns background warnings off for the rest of the
/// session, which the viewer sees as denied.
class LocalNotificationBackgroundWarnings
    implements BackgroundWarningPermission, BackgroundWarningScheduler {
  LocalNotificationBackgroundWarnings({
    required this._plugin,
    required this._permissions,
    this._now = DateTime.now,
  });

  /// The plugin rejects a time in the past and sends times in whole
  /// seconds, so a warning due sooner than this is skipped.
  static const minimumLead = Duration(seconds: 1);

  final FlutterLocalNotificationsPlugin _plugin;
  final LocalNotificationPermissions _permissions;
  final DateTime Function() _now;
  Future<void> _queue = Future.value();
  bool _isInitialized = false;
  bool _hasFailed = false;

  // The platforms never prompt again after a denial, so a request after the
  // first in this process only reads the result.
  bool _hasAsked = false;

  @override
  Future<BackgroundWarningAccess> check() =>
      _run(_readAccess, onFailure: BackgroundWarningAccess.denied);

  @override
  Future<BackgroundWarningAccess> request() => _run(() async {
    if (!_hasAsked) {
      _hasAsked = true;
      await _permissions.ask();
    }
    return _readAccess();
  }, onFailure: BackgroundWarningAccess.denied);

  @override
  void scheduleAt(List<DateTime> times) => _runLater(() async {
    await _plugin.cancelAll();
    final earliest = _now().add(minimumLead);
    for (final (id, time) in times.indexed) {
      if (time.isBefore(earliest)) continue;
      await _schedule(id, time);
    }
  });

  @override
  void cancelAll() => _runLater(_plugin.cancelAll);

  Future<BackgroundWarningAccess> _readAccess() async {
    if (await _permissions.isGranted()) return BackgroundWarningAccess.allowed;
    return _hasAsked
        ? BackgroundWarningAccess.denied
        : BackgroundWarningAccess.notRequested;
  }

  Future<void> _schedule(int id, DateTime time) => _plugin.zonedSchedule(
    id: id,
    scheduledDate: tz.TZDateTime.from(time.toUtc(), tz.UTC),
    notificationDetails: JumpScareNotification.details,
    androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    title: JumpScareNotification.title,
  );

  void _runLater(Future<void> Function() action) =>
      unawaited(_run(action, onFailure: null));

  Future<T> _run<T>(Future<T> Function() action, {required T onFailure}) {
    final result = _queue.then((_) => _guarded(action, onFailure));
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<T> _guarded<T>(Future<T> Function() action, T onFailure) async {
    if (_hasFailed) return onFailure;
    // The ports promise never to throw, so any failure, not only a platform
    // one, is reported and turns background warnings off.
    try {
      await _initialize();
      return await action();
    } on Object catch (error, stack) {
      return _fail(error, stack, onFailure);
    }
  }

  Future<void> _initialize() async {
    if (_isInitialized) return;
    await _plugin.initialize(settings: JumpScareNotification.initialization);
    _isInitialized = true;
  }

  T _fail<T>(Object error, StackTrace stack, T onFailure) {
    _hasFailed = true;
    reportPlatformFailure(
      error,
      stack,
      library: 'background warnings',
      action: 'using notifications',
    );
    return onFailure;
  }
}
