import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/haptic_check_controller.dart';
import 'package:jump_scare_app/ui/components/haptic_status_card.dart';
import 'package:jump_scare_app/ui/screens/ready_screen.dart';

import '../screens/ready_screen_harness.dart';
import 'golden_test_case.dart';

final _screen = find.byType(ReadyScreen);

Future<void> _tested(WidgetTester tester) async {
  await openReady(tester);
  await tapAndSettle(tester, testButton);
  // Past the cooldown, so the image shows the state the user lingers in.
  await tester.pump(HapticCheckController.testCooldown);
}

void main() {
  testGolden(
    'AC-13: ready screen, not tested yet',
    goldenFile: 'goldens/ready_screen_default.png',
    subject: _screen,
    pumpState: openReady,
  );

  testGolden(
    'AC-13: ready screen, vibration sent, asking whether it was felt',
    goldenFile: 'goldens/ready_screen_tested.png',
    subject: _screen,
    pumpState: _tested,
  );

  testGolden(
    'AC-13: ready screen, vibration unavailable',
    goldenFile: 'goldens/ready_screen_unavailable.png',
    subject: _screen,
    pumpState: (tester) => openReady(tester, isUnavailable: true),
  );

  testGolden(
    'AC-13: ready screen, vibration not felt',
    goldenFile: 'goldens/ready_screen_not_felt.png',
    subject: _screen,
    pumpState: (tester) async {
      await _tested(tester);
      await tapAndSettle(tester, find.text(HapticStatusCard.notFeltLabel));
    },
  );

  testGolden(
    'AC-13: ready screen at 2x text',
    goldenFile: 'goldens/ready_screen_large_text.png',
    subject: _screen,
    pumpState: (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openReady(tester);
    },
  );
}
