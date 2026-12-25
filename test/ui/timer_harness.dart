import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';

import 'app_harness.dart';
import 'watch_movie.dart';

/// Opens [movie] in a fresh app, starts the timer, and returns the harness.
Future<AppHarness> startWatching(WidgetTester tester, Movie movie) async {
  final app = AppHarness([movie]);
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  await watchMovie(tester);
  return app;
}

/// Moves the timer to [elapsed] (time only moves while playing) and settles.
Future<void> tickTo(
  WidgetTester tester,
  AppHarness app,
  Duration elapsed,
) async {
  app.clock.tickAt(elapsed);
  await tester.pumpAndSettle();
}

/// Taps the round play/pause control, whichever it shows, and settles.
Future<void> tapPlaybackControl(WidgetTester tester) async {
  await tester.tap(find.byType(PlaybackControl));
  await tester.pumpAndSettle();
}
