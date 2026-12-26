import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/application/playback_status.dart';
import 'package:scaredy_cat/domain/scare_countdown.dart';
import 'package:scaredy_cat/ui/components/now_playing_bar.dart';
import 'package:scaredy_cat/ui/theme/app_sizes.dart';

import '../record_platform_messages.dart';
import '../theme/contrast_ratio.dart';
import 'component_harness.dart';
import 'now_playing_bar_harness.dart';

const _playingLabel =
    'Now playing: $barTitle. Next warning in, 2 minutes 5 seconds. '
    'Opens the movie.';

final _states = <String, (PlaybackStatus, ScareCountdown?)>{
  'playing': (PlaybackStatus.playing, secondsLeft(125)),
  'imminent': (PlaybackStatus.playing, secondsLeft(9)),
  'paused': (PlaybackStatus.paused, secondsLeft(125)),
  'no more warnings': (PlaybackStatus.playing, null),
  'finished': (PlaybackStatus.finished, null),
};

void main() {
  testWidgets('AC-12: the bar is one button node with the full label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));

    expect(
      tester.getSemantics(find.bySemanticsLabel(_playingLabel)),
      isSemantics(isButton: true, hasTapAction: true, isLiveRegion: false),
    );
    expect(find.bySemanticsLabel(barTitle), findsNothing);
    expect(find.bySemanticsLabel('02:05'), findsNothing);
    semantics.dispose();
  });

  testWidgets('AC-12: states without a time leave it out of the label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpBar(tester, PlaybackStatus.paused, secondsLeft(125));
    expect(
      find.bySemanticsLabel('Now playing: $barTitle. Paused. Opens the movie.'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('AC-12: only a label change is announced', (tester) async {
    final announced = recordAnnouncements(tester);
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(12));

    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(11));
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(10));
    expect(announced, isEmpty);

    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(9));
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(8));
    expect(announced, ['Jump scare now']);
  });

  testWidgets('AC-13: the whole bar is a full-width target of 56 dp+', (
    tester,
  ) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));

    final size = tester.getSize(find.byType(NowPlayingBar));
    expect(size.width, phoneWidth);
    expect(size.height, greaterThanOrEqualTo(AppSizes.nowPlayingBarHeight));
  });

  testWidgets('AC-13: at 2x text it grows without overflow', (tester) async {
    await pumpBar(tester, PlaybackStatus.playing, secondsLeft(125));
    final normalHeight = tester.getSize(find.byType(NowPlayingBar)).height;

    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      textScale: 2,
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(NowPlayingBar)).height,
      greaterThan(normalHeight),
    );
    expect(tester.widget<Text>(find.text(barTitle)).maxLines, 1);
  });

  for (final MapEntry(key: name, value: (status, countdown))
      in _states.entries) {
    testWidgets('AC-13: text in the $name state reaches 4.5:1', (tester) async {
      await pumpBar(tester, status, countdown);
      await tester.pumpAndSettle();
      final scheme = barScheme(tester);

      for (final text in tester.widgetList<Text>(
        find.descendant(
          of: find.byType(NowPlayingBar),
          matching: find.byType(Text),
        ),
      )) {
        final color = text.style?.color ?? scheme.onSurface;
        for (final fill in [
          scheme.surfaceContainer,
          scheme.surfaceContainerHighest,
        ]) {
          expect(contrastRatio(color, fill), greaterThanOrEqualTo(4.5));
        }
      }
    });
  }

  testWidgets('AC-14: pressing shows surfaceHigh and tapping is silent', (
    tester,
  ) async {
    var taps = 0;
    await pumpBar(
      tester,
      PlaybackStatus.playing,
      secondsLeft(125),
      onTap: () => taps++,
    );
    final calls = recordPlatformCalls(tester);

    final ink = tester.widget<InkWell>(find.byType(InkWell));
    expect(ink.highlightColor, barScheme(tester).surfaceContainerHighest);
    expect(ink.enableFeedback, isFalse);

    await tester.tap(find.byType(NowPlayingBar));
    await tester.pumpAndSettle();

    expect(taps, 1);
    expect(calls, isEmpty, reason: 'no haptic and no system sound');
  });
}
