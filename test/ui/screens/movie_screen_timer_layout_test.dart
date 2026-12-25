import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../large_text_phone.dart';

final _movie = movieWithScaresAt('The Haunting of Hill House', [
  const Duration(hours: 1, minutes: 30),
]);

const _countdown = '1:29:18';

Future<void> _playAt42Seconds(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  final watch = find.text(MovieScreen.watchLabel);
  await tester.scrollUntilVisible(watch, 100);
  await tester.tap(watch);
  await tester.pump();
  app.clock.tickAt(seconds(42));
  await tester.pumpAndSettle();
}

/// The control can be reached: scrolled into view and hit-testable.
Future<void> _expectControlReachable(WidgetTester tester) async {
  final control = find.byTooltip(PlaybackControl.pauseLabel);
  await tester.ensureVisible(control);
  await tester.pumpAndSettle();
  await tester.tap(control);
  await tester.pump();
  expect(find.byTooltip(PlaybackControl.playLabel), findsOneWidget);
}

/// The countdown is drawn smaller than its natural size.
void _expectCountdownScaledDown(WidgetTester tester) {
  final text = find.text(_countdown);
  final drawn = tester.getRect(text).width;
  final natural = tester.renderObject<RenderBox>(text).size.width;
  expect(drawn, lessThan(natural));
}

void main() {
  testWidgets('AC-5: at 200% text the timer fits and scrolls', (tester) async {
    useLargeTextOnPhone(tester);

    await _playAt42Seconds(tester);

    expect(tester.takeException(), isNull);
    _expectCountdownScaledDown(tester);
    await _expectControlReachable(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AC-5: at 200 px wide the timer fits', (tester) async {
    tester.view.physicalSize = const Size(200, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _playAt42Seconds(tester);

    expect(tester.takeException(), isNull);
    _expectCountdownScaledDown(tester);
    await _expectControlReachable(tester);
  });
}
