import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/domain/background_warning_access.dart';
import 'package:scaredy_cat/ui/components/status_message.dart';

/// The icon and words for each background warning state: the only place
/// that knows this copy. None of it mentions a scare, so it can't spoil one.
abstract final class NotificationStatusMessage {
  static const turnOnLabel = 'Turn on background warnings';

  /// Null for [BackgroundWarningAccess.unsupported], which shows no card.
  static StatusMessage? of(BackgroundWarningAccess access) => switch (access) {
    BackgroundWarningAccess.unsupported => null,
    BackgroundWarningAccess.notRequested => notRequested,
    BackgroundWarningAccess.allowed => allowed,
    BackgroundWarningAccess.denied => denied,
  };

  static const notRequested = StatusMessage(
    Icons.notifications_none,
    'Background warnings are off. Allow notifications to get a buzz when the '
    'screen is locked or you switch apps.',
  );
  static const allowed = StatusMessage(
    Icons.notifications_active_outlined,
    'Background warnings are on. You will get a quiet notification at each '
    'jump scare if you leave the app or lock the screen.',
  );
  static const denied = StatusMessage(
    Icons.notifications_off_outlined,
    'Background warnings are off. Keep the app open and the screen on to feel '
    'every warning. You can turn notifications on in your phone settings.',
    isWarning: true,
  );
}
