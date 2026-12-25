import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../application/playback_rig.dart';
import '../../fakes/scare_at.dart';
import 'golden_frame.dart';
import 'golden_test_case.dart';

const _surfaceSize = Size(360, 120);

Future<PlaybackRig> _pumpPlaying(WidgetTester tester) async {
  final rig = PlaybackRig(movieWithScaresAt('Movie A', [seconds(5)]))
    ..playThrough([seconds(42)]);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: rig.controller,
      child: const GoldenFrame(Center(child: PlaybackComponent())),
    ),
  );
  return rig;
}

void main() {
  testGolden(
    'AC-11 (#92 AC-2): playing, the timer panel shows a visible pause icon',
    goldenFile: 'goldens/playback_component_playing.png',
    surface: _surfaceSize,
    subject: find.byType(PlaybackComponent),
    pumpState: _pumpPlaying,
  );

  testGolden(
    'AC-11 (#92 AC-1): paused, the timer panel shows a visible play icon',
    goldenFile: 'goldens/playback_component_paused.png',
    surface: _surfaceSize,
    subject: find.byType(PlaybackComponent),
    pumpState: (tester) async {
      final rig = await _pumpPlaying(tester);
      rig.controller.pause();
      await tester.pump();
    },
  );
}
