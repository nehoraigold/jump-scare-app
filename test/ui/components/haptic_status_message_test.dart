import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/haptic_check_status.dart';
import 'package:jump_scare_app/ui/components/haptic_status_message.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('each status has the spec icon, words and warning flag', () {
    const expected = {
      HapticCheckStatus.notTested: (
        Icons.help_outline,
        'Not tested yet. Tap Test vibration to check your phone.',
        false,
      ),
      HapticCheckStatus.sent: (
        Icons.check_circle_outline,
        'Vibration sent. If you felt it, you are set.',
        false,
      ),
      HapticCheckStatus.felt: (
        Icons.check_circle_outline,
        'Vibration sent. If you felt it, you are set.',
        false,
      ),
      HapticCheckStatus.unavailable: (
        Icons.warning_amber_rounded,
        'Vibration is unavailable on this device. You will get no alerts, but '
            'the timer still runs.',
        true,
      ),
      HapticCheckStatus.notFelt: (
        Icons.warning_amber_rounded,
        'No vibration felt. Check that vibration or haptics are on in your '
            'phone settings, then test again.',
        true,
      ),
    };

    expect(expected.keys, unorderedEquals(HapticCheckStatus.values));
    expected.forEach((status, spec) {
      final message = HapticStatusMessage.of(status);

      expect(
        (message.icon, message.text, message.isWarning),
        spec,
        reason: status.name,
      );
    });
  });
}
