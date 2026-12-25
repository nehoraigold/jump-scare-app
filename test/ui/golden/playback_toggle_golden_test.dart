import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../application/playback_rig.dart';
import '../../fakes/scare_at.dart';

const _surfaceSize = Size(360, 120);

Future<PlaybackRig> _pumpPanel(WidgetTester tester) async {
  tester.view.physicalSize = _surfaceSize;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final rig = PlaybackRig(movieWithScaresAt('Movie A', [seconds(5)]));
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: rig.controller,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        home: const Scaffold(body: Center(child: PlaybackComponent())),
      ),
    ),
  );
  return rig;
}

void main() {
  testWidgets('AC-1: stopped, the timer panel shows a visible play icon', (
    tester,
  ) async {
    await _pumpPanel(tester);

    await expectLater(
      find.byType(PlaybackComponent),
      matchesGoldenFile('goldens/playback_stopped.png'),
    );
  });

  testWidgets('AC-2: running, the timer panel shows a visible pause icon', (
    tester,
  ) async {
    final rig = await _pumpPanel(tester);
    rig.controller.start();
    await tester.pump();

    await expectLater(
      find.byType(PlaybackComponent),
      matchesGoldenFile('goldens/playback_running.png'),
    );
  });
}
