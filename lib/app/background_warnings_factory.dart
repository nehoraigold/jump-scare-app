import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:scaredy_cat/data/local_notification_background_warnings.dart';
import 'package:scaredy_cat/data/local_notification_permissions.dart';
import 'package:scaredy_cat/data/no_background_warnings.dart';
import 'package:scaredy_cat/domain/background_warning_permission.dart';
import 'package:scaredy_cat/domain/background_warning_scheduler.dart';

/// Picks how this platform warns while the app is hidden: notifications on
/// Android and iOS phones, nothing on the web or desktop. Both ports come
/// from one implementation.
abstract final class BackgroundWarningsFactory {
  static ({
    BackgroundWarningPermission permission,
    BackgroundWarningScheduler scheduler,
  })
  create({required TargetPlatform platform, required bool isWeb}) {
    final isPhone =
        platform == TargetPlatform.android || platform == TargetPlatform.iOS;
    if (isWeb || !isPhone) {
      const none = NoBackgroundWarnings();
      return (permission: none, scheduler: none);
    }
    final plugin = FlutterLocalNotificationsPlugin();
    final warnings = LocalNotificationBackgroundWarnings(
      plugin: plugin,
      permissions: LocalNotificationPermissions(plugin),
    );
    return (permission: warnings, scheduler: warnings);
  }
}
