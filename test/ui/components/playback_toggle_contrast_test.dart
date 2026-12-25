import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../application/playback_rig.dart';
import '../../fakes/scare_at.dart';
import '../theme/contrast_ratio.dart';
import 'playback_panel_harness.dart';

const _aaMinimum = 4.5;

Future<PlaybackRig> _pumpPanel(WidgetTester tester) async {
  final rig = PlaybackRig(movieWithScaresAt('Movie A', [seconds(5)]));
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: rig.controller,
      child: MaterialApp(
        theme: AppTheme.build(),
        home: const Scaffold(body: PlaybackComponent()),
      ),
    ),
  );
  return rig;
}

void _expectVisible(WidgetTester tester, IconData icon) {
  final iconColor = PlaybackPanelHarness.toggleIconColor(tester, icon);
  final circleColor = PlaybackPanelHarness.toggleCircleColor(tester);
  expect(iconColor, isNotNull);
  expect(circleColor, isNotNull);

  final ratio = contrastRatio(iconColor!, circleColor!);
  expect(ratio, greaterThanOrEqualTo(_aaMinimum), reason: '$ratio:1');
}

void main() {
  testWidgets('AC-3: stopped, the play icon contrasts with its circle', (
    tester,
  ) async {
    await _pumpPanel(tester);

    _expectVisible(tester, Icons.play_arrow);
  });

  testWidgets('AC-3: running, the pause icon contrasts with its circle', (
    tester,
  ) async {
    final rig = await _pumpPanel(tester);
    rig.controller.start();
    await tester.pump();

    _expectVisible(tester, Icons.pause);
  });
}
