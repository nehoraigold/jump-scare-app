import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

import 'component_harness.dart';

final _control = find.byType(PlaybackControl);
final _play = find.byIcon(Icons.play_arrow_rounded);
final _pause = find.byIcon(Icons.pause_rounded);

Future<void> _pumpControl(
  WidgetTester tester, {
  required bool isPlaying,
  VoidCallback? onPressed,
  double textScale = 1.0,
}) => pumpComponent(
  tester,
  PlaybackControl(isPlaying: isPlaying, onPressed: onPressed),
  textScale: textScale,
);

void _expectShowsPlay({required bool play}) {
  expect(_play, play ? findsOneWidget : findsNothing);
  expect(_pause, play ? findsNothing : findsOneWidget);
  final label = play ? PlaybackControl.playLabel : PlaybackControl.pauseLabel;
  expect(find.byTooltip(label), findsOneWidget);
}

void _expectSizes(WidgetTester tester) {
  expect(tester.getSize(_control), const Size.square(AppSizes.playbackControl));
  expect(
    tester.getSize(find.byType(Icon)),
    const Size.square(AppSizes.playbackControlIcon),
  );
  final button = tester.widget<IconButton>(find.byType(IconButton));
  expect(button.style!.shape!.resolve({}), const CircleBorder());
}

void main() {
  testWidgets('AC-9: when paused it offers Play', (tester) async {
    await _pumpControl(tester, isPlaying: false, onPressed: () {});

    _expectShowsPlay(play: true);
    expect(PlaybackControl.playLabel, 'Play movie');
  });

  testWidgets('AC-10: when playing it offers Pause', (tester) async {
    await _pumpControl(tester, isPlaying: true, onPressed: () {});

    _expectShowsPlay(play: false);
    expect(PlaybackControl.pauseLabel, 'Pause movie');
  });

  testWidgets('AC-11: icon and label follow isPlaying on every tap', (
    tester,
  ) async {
    var isPlaying = false;
    var taps = 0;
    final shown = <bool>[];
    for (var i = 0; i < 3; i++) {
      await _pumpControl(
        tester,
        isPlaying: isPlaying,
        onPressed: () {
          taps++;
          isPlaying = !isPlaying;
        },
      );
      shown.add(_play.evaluate().isNotEmpty);
      await tester.tap(_control);
    }

    expect(taps, 3);
    expect(shown, [true, false, true]);
  });

  testWidgets('AC-12: a 72 dp circle with a 40 dp icon', (tester) async {
    await _pumpControl(tester, isPlaying: false, onPressed: () {});

    _expectSizes(tester);
  });

  testWidgets('AC-12: keeps its size at 2x text', (tester) async {
    await _pumpControl(tester, isPlaying: true, onPressed: () {}, textScale: 2);

    _expectSizes(tester);
  });
}
