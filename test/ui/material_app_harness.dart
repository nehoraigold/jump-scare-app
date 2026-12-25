import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jump_scare_app/application/movie_selection.dart';
import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_type.dart';
import 'package:jump_scare_app/domain/movie.dart';

import '../fakes/fake_playback_clock.dart';
import '../fakes/recording_jump_scare_alert.dart';

final testMovie = Movie(
  title: 'The Haunting',
  jumpScares: [
    JumpScare(
      time: const Duration(seconds: 5),
      description: 'Door slams',
      type: JumpScareType.major,
    ),
  ],
);

/// Pumps [child] inside a `material_ui` [MaterialApp] that provides
/// [selection] and a [PlaybackController] over fakes, and returns that
/// controller.
///
/// The test font is wider than the bundled E1234 font and the playback card
/// is a fixed 300px wide, so the text is scaled down to keep it from
/// overflowing.
Future<PlaybackController> pumpInMaterialApp(
  WidgetTester tester,
  Widget child, {
  MovieSelection? selection,
}) async {
  tester.platformDispatcher.textScaleFactorTestValue = 0.5;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final movieSelection = selection ?? MovieSelection();
  final playback = PlaybackController(
    selection: movieSelection,
    clock: FakePlaybackClock(),
    alert: RecordingJumpScareAlert(),
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => movieSelection),
        ChangeNotifierProvider(create: (_) => playback),
      ],
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
  return playback;
}
