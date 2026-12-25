import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:jump_scare_app/domain/haptic_device.dart';

/// The vibration motor, reached through Flutter's platform haptics.
///
/// Flutter can't ask whether a motor exists, so availability comes from the
/// platform alone and is reported only when it certainly has none.
class PlatformHapticDevice implements HapticDevice {
  const PlatformHapticDevice({required this.platform, required this.isWeb});

  final TargetPlatform platform;
  final bool isWeb;

  @override
  bool get isUnavailable => switch (platform) {
    TargetPlatform.windows ||
    TargetPlatform.linux ||
    TargetPlatform.macOS => true,
    // Every iOS browser runs WebKit, which has no Vibration API.
    TargetPlatform.iOS => isWeb,
    TargetPlatform.android || TargetPlatform.fuchsia => false,
  };

  @override
  void vibrate() {
    // Not awaited, and failures are reported instead of rethrown: a missed
    // buzz must never interrupt playback.
    unawaited(HapticFeedback.vibrate().catchError(_report));
  }

  static void _report(Object error, StackTrace stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'haptic device',
        context: ErrorDescription('while vibrating'),
      ),
    );
  }
}
