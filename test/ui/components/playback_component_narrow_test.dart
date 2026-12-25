import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import 'playback_panel_harness.dart';

const _narrow = 200.0;

/// 200 px minus the 20 px screen padding on each side.
const _narrowPanelMaxWidth = 160.0;

const _minTapTarget = 48.0;

void main() {
  for (final (id, scale) in [('AC-1', 0.5), ('AC-2', 1.0), ('AC-3', 2.0)]) {
    testWidgets('$id: at 200 px and text scale $scale the panel fits', (
      tester,
    ) async {
      await PlaybackPanelHarness().pump(
        tester,
        width: _narrow,
        textScale: scale,
      );

      expect(tester.takeException(), isNull);
      expect(PlaybackPanelHarness.countdown('0:00:00'), findsOneWidget);
    });
  }

  testWidgets('AC-4: at 200 px the countdown is one line inside the panel', (
    tester,
  ) async {
    await PlaybackPanelHarness().pump(tester, width: _narrow);

    final panel = tester.getRect(PlaybackPanelHarness.panel);
    final text = tester.getRect(PlaybackPanelHarness.countdown('0:00:00'));
    expect(panel.width, lessThanOrEqualTo(_narrowPanelMaxWidth));
    expect(PlaybackPanelHarness.isOneLine(tester, '0:00:00'), isTrue);
    expect(panel.intersect(text), text);
  });

  testWidgets('E-1: at 200 px and scale 2.0 a long time shrinks, not clips', (
    tester,
  ) async {
    final harness = PlaybackPanelHarness();
    await harness.pump(tester, width: _narrow, textScale: 2.0);

    harness.controller.start();
    harness.rig.clock.tickAt(
      const Duration(hours: 1, minutes: 59, seconds: 59),
    );
    await tester.pump();

    final panel = tester.getRect(PlaybackPanelHarness.panel);
    final text = tester.getRect(PlaybackPanelHarness.countdown('1:59:59'));
    expect(tester.takeException(), isNull);
    expect(panel.intersect(text), text);
    expect(PlaybackPanelHarness.isUnscaled(tester, '1:59:59'), isFalse);
  });

  testWidgets('E-2: at 200 px both play states fit and show their icon', (
    tester,
  ) async {
    final harness = PlaybackPanelHarness();
    await harness.pump(tester, width: _narrow);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);

    harness.controller.toggle();
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byIcon(Icons.pause), findsOneWidget);
  });

  testWidgets('E-3: at 200 px several ticks rebuild without an exception', (
    tester,
  ) async {
    final harness = PlaybackPanelHarness();
    await harness.pump(tester, width: _narrow);
    harness.controller.start();

    for (var second = 1; second <= 5; second++) {
      harness.rig.clock.tickAt(seconds(second));
      await tester.pump();
      expect(tester.takeException(), isNull, reason: 'at second $second');
    }
    expect(PlaybackPanelHarness.countdown('0:00:05'), findsOneWidget);
  });

  testWidgets('E-4: at 200 px and scale 2.0 the toggle works and is 48 dp', (
    tester,
  ) async {
    final harness = PlaybackPanelHarness();
    await harness.pump(tester, width: _narrow, textScale: 2.0);

    await tester.tap(find.byType(IconButton));
    await tester.pump();

    final button = tester.getRect(find.byType(IconButton));
    expect(harness.controller.isPlaying, isTrue);
    expect(button.width, greaterThanOrEqualTo(_minTapTarget));
    expect(button.height, greaterThanOrEqualTo(_minTapTarget));
    final panel = tester.getRect(PlaybackPanelHarness.panel);
    expect(panel.intersect(button), button);
  });
}
