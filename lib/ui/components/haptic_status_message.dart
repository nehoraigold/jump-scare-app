import 'package:jump_scare_app/application/haptic_check_status.dart';
import 'package:material_ui/material_ui.dart';

/// The icon and words for each vibration check status: the only place that
/// knows this copy.
class HapticStatusMessage {
  const HapticStatusMessage._(this.icon, this.text, {this.isWarning = false});

  factory HapticStatusMessage.of(HapticCheckStatus status) => switch (status) {
    HapticCheckStatus.notTested => notTested,
    HapticCheckStatus.sent || HapticCheckStatus.felt => sent,
    HapticCheckStatus.unavailable => unavailable,
    HapticCheckStatus.notFelt => notFelt,
  };

  static const notTested = HapticStatusMessage._(
    Icons.help_outline,
    'Not tested yet. Tap Test vibration to check your phone.',
  );
  static const sent = HapticStatusMessage._(
    Icons.check_circle_outline,
    'Vibration sent. If you felt it, you are set.',
  );
  static const unavailable = HapticStatusMessage._(
    Icons.warning_amber_rounded,
    'Vibration is unavailable on this device. You will get no alerts, but '
    'the timer still runs.',
    isWarning: true,
  );
  static const notFelt = HapticStatusMessage._(
    Icons.warning_amber_rounded,
    'No vibration felt. Check that vibration or haptics are on in your phone '
    'settings, then test again.',
    isWarning: true,
  );

  final IconData icon;
  final String text;
  final bool isWarning;
}
