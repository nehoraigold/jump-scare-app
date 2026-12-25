import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_alert.dart';

/// Vibrates the device at each jump scare.
class HapticJumpScareAlert implements JumpScareAlert {
  const HapticJumpScareAlert();

  @override
  void warn(JumpScare jumpScare) {
    // Not awaited, and failures are reported instead of rethrown: a missed
    // buzz must never interrupt playback.
    unawaited(HapticFeedback.vibrate().catchError(_report));
  }

  static void _report(Object error, StackTrace stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'jump scare alert',
        context: ErrorDescription('while vibrating for a jump scare'),
      ),
    );
  }
}
