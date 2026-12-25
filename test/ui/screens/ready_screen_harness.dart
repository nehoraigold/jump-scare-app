import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_type.dart';
import 'package:jump_scare_app/domain/movie.dart';
import 'package:jump_scare_app/ui/components/haptic_status_card.dart';
import 'package:jump_scare_app/ui/components/haptic_status_message.dart';
import 'package:jump_scare_app/ui/screens/ready_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_harness.dart';
import '../watch_movie.dart';

const readyMovie = Movie(
  title: 'The Haunting',
  jumpScares: [
    JumpScare(
      time: Duration(seconds: 5),
      description: 'A door slams behind her',
      type: JumpScareType.major,
    ),
  ],
);

/// Opens [movie] in the full app over fakes and taps Watch Movie, so the
/// Ready screen is on top. [isUnavailable] sets the fake device first.
Future<AppHarness> openReady(
  WidgetTester tester, {
  bool isUnavailable = false,
  Movie movie = readyMovie,
}) async {
  final app = AppHarness([movie]);
  app.hapticDevice.isUnavailable = isUnavailable;
  await app.pump(tester);
  await app.openMovie(tester, movie.title);
  await openReadyScreen(tester);
  return app;
}

Future<void> tapAndSettle(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pumpAndSettle();
}

final testButton = find.text(ReadyScreen.testLabel);
final startButton = find.text(ReadyScreen.startLabel);

PlaybackController playbackOf(WidgetTester tester) =>
    tester.element(find.byType(MaterialApp)).read<PlaybackController>();

/// Expects the status card to show [message]'s words and icon.
void expectCardShows(HapticStatusMessage message) {
  final card = find.byType(HapticStatusCard);
  expect(
    find.descendant(of: card, matching: find.text(message.text)),
    findsOneWidget,
  );
  expect(
    find.descendant(of: card, matching: find.byIcon(message.icon)),
    findsOneWidget,
  );
}
