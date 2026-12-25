import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';

final _movie = movieWithScaresAt('The Haunting', [seconds(5)]);

final _pauseButton = find.byTooltip(PlaybackComponent.pauseLabel);
final _playButton = find.byTooltip(PlaybackComponent.playLabel);

Future<AppHarness> _startWatching(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await tester.tap(find.text('Watch Movie'));
  await tester.pump();
  return app;
}

Future<void> _tickAt(WidgetTester tester, AppHarness app, Duration time) {
  app.clock.tickAt(time);
  return tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder button) async {
  await tester.tap(button);
  await tester.pump();
}

void _expectShowsPause() {
  expect(find.byIcon(Icons.pause), findsOneWidget);
  expect(find.byIcon(Icons.play_arrow), findsNothing);
  expect(_pauseButton, findsOneWidget);
}

void _expectShowsPlay() {
  expect(find.byIcon(Icons.play_arrow), findsOneWidget);
  expect(find.byIcon(Icons.pause), findsNothing);
  expect(_playButton, findsOneWidget);
}

void main() {
  testWidgets('AC-7: just after starting, the timer reads 0:00:00', (
    tester,
  ) async {
    await _startWatching(tester);

    expect(find.text('0:00:00'), findsOneWidget);
  });

  testWidgets('AC-8: the timer shows elapsed time as h:mm:ss', (tester) async {
    final app = await _startWatching(tester);
    const expected = {
      59: '0:00:59',
      60: '0:01:00',
      65: '0:01:05',
      3600: '1:00:00',
    };

    for (final MapEntry(key: secs, value: text) in expected.entries) {
      await _tickAt(tester, app, seconds(secs));
      expect(find.text(text), findsOneWidget, reason: '$secs s');
    }
  });

  testWidgets('AC-9: while playing it offers Pause, and pausing freezes time', (
    tester,
  ) async {
    final app = await _startWatching(tester);
    await _tickAt(tester, app, seconds(10));
    _expectShowsPause();

    await _tap(tester, _pauseButton);
    await _tickAt(tester, app, seconds(20));

    _expectShowsPlay();
    expect(find.text('0:00:10'), findsOneWidget);
  });

  testWidgets('AC-10: tapping Play resumes and time advances again', (
    tester,
  ) async {
    final app = await _startWatching(tester);
    await _tap(tester, _pauseButton);

    await _tap(tester, _playButton);
    await _tickAt(tester, app, seconds(30));

    _expectShowsPause();
    expect(find.text('0:00:30'), findsOneWidget);
  });

  testWidgets('E-5: pausing exactly at a scare warns once, not on resume', (
    tester,
  ) async {
    final app = await _startWatching(tester);
    await _tickAt(tester, app, seconds(5));
    await _tap(tester, _pauseButton);

    await _tap(tester, _playButton);
    await _tickAt(tester, app, seconds(5));
    await _tickAt(tester, app, seconds(6));

    expect(app.alert.warned, [_movie.jumpScares.single]);
  });

  testWidgets('E-5: the timer shows the exact time it was paused at', (
    tester,
  ) async {
    final app = await _startWatching(tester);
    await _tickAt(tester, app, seconds(5));

    await _tap(tester, _pauseButton);

    // The scare tile below shows the same time, so look only in the timer.
    expect(
      find.descendant(
        of: find.byType(PlaybackComponent),
        matching: find.text('0:00:05'),
      ),
      findsOneWidget,
    );
  });
}
