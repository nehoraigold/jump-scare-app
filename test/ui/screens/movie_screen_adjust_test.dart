import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/adjust_time_row.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';

/// The movie "ends" at its last scare, 2:00.
final _movie = movieWithScaresAt('Two Scares', [seconds(60), seconds(120)]);

Future<AppHarness> _watch(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await tester.tap(find.text(MovieScreen.watchLabel));
  await tester.pump();
  return app;
}

Future<void> _tickAt(WidgetTester tester, AppHarness app, int second) async {
  app.clock.tickAt(seconds(second));
  await tester.pumpAndSettle();
}

bool _isEnabled(WidgetTester tester, String label) => tester
    .widget<FilledButton>(
      find.ancestor(of: find.text(label), matching: find.byType(FilledButton)),
    )
    .enabled;

List<bool> _states(WidgetTester tester) => [
  for (final label in ['-30 s', '-15 s', '+15 s', '+30 s'])
    _isEnabled(tester, label),
];

/// Records what the app asks screen readers to announce.
List<String> _recordAnnouncements(WidgetTester tester) {
  final announced = <String>[];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final event = message! as Map<Object?, Object?>;
      final data = event['data']! as Map<Object?, Object?>;
      if (event['type'] == 'announce') {
        announced.add(data['message']! as String);
      }
      return null;
    },
  );
  addTearDown(
    () => messenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      null,
    ),
  );
  return announced;
}

void main() {
  testWidgets('AC-3: a tap updates the time and countdown on the next frame', (
    tester,
  ) async {
    final app = await _watch(tester);
    await _tickAt(tester, app, 18);
    expect(find.text('0:00:18'), findsOneWidget);
    expect(find.text('00:42'), findsOneWidget);

    await tester.tap(find.text('+15 s'));
    await tester.pump();

    expect(find.text('0:00:33'), findsOneWidget);
    expect(find.text('00:27'), findsOneWidget);
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('AC-4: adjusting while paused keeps it paused', (tester) async {
    final app = await _watch(tester);
    await _tickAt(tester, app, 18);
    await tester.tap(find.byTooltip(PlaybackControl.pauseLabel));
    await tester.pump();

    await tester.tap(find.text('-15 s'));
    await tester.pump();

    expect(find.text('0:00:03'), findsOneWidget);
    expect(app.clock.isRunning, isFalse);
    expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
  });

  testWidgets('AC-9: a tap announces only the new time', (tester) async {
    final announced = _recordAnnouncements(tester);
    final app = await _watch(tester);
    await _tickAt(tester, app, 18);

    await tester.tap(find.text('+30 s'));
    await tester.pump();

    expect(announced, [AdjustTimeRow.movedTo(seconds(48))]);
    expect(announced.single, 'Moved to 0:00:48');
    for (final scare in _movie.jumpScares) {
      expect(find.textContaining(scare.description), findsNothing);
    }
  });

  testWidgets('AC-12: no row before the movie starts', (tester) async {
    final app = AppHarness([_movie]);
    await app.pump(tester);
    await app.openMovie(tester, _movie.title);

    expect(find.byType(AdjustTimeRow), findsNothing);
  });

  testWidgets('AC-12: minus disabled at 0:00, plus disabled at the end', (
    tester,
  ) async {
    final app = await _watch(tester);
    expect(_states(tester), [false, false, true, true]);

    await _tickAt(tester, app, 60);
    expect(_states(tester), [true, true, true, true]);

    await _tickAt(tester, app, 120);
    expect(_states(tester), [true, true, false, false]);
  });

  testWidgets('E-10: past the end the row stays, with plus disabled', (
    tester,
  ) async {
    final app = await _watch(tester);

    await _tickAt(tester, app, 150);

    expect(find.byType(AdjustTimeRow), findsOneWidget);
    expect(_states(tester), [true, true, false, false]);
  });

  testWidgets('the row sits above the control, in thumb reach', (tester) async {
    await _watch(tester);

    expect(
      tester.getRect(find.byType(AdjustTimeRow)).bottom,
      lessThan(tester.getRect(find.byType(PlaybackControl)).top),
    );
  });
}
