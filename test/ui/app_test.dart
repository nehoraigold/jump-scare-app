import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/app/jump_scare_app.dart';
import 'package:jump_scare_app/ui/screens/about_screen.dart';
import 'package:jump_scare_app/ui/screens/main_screen.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_playback_clock.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/recording_haptic_device.dart';
import '../fakes/recording_jump_scare_alert.dart';
import '../fakes/recording_tap_feedback.dart';

JumpScareApp _app() => JumpScareApp(
  movieReader: PendingMovieReader(),
  createPlaybackClock: FakePlaybackClock.new,
  jumpScareAlert: RecordingJumpScareAlert(),
  hapticDevice: RecordingHapticDevice(),
  tapFeedback: RecordingTapFeedback(),
);

void main() {
  testWidgets('AC-7: the app root builds and shows the home screen', (
    tester,
  ) async {
    await tester.pumpWidget(_app());

    expect(tester.takeException(), isNull);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
  });

  testWidgets('the navigation bar switches between Movies and About', (
    tester,
  ) async {
    await tester.pumpWidget(_app());

    await tester.tap(find.text('About'));
    await tester.pump();
    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.byType(MainScreen), findsNothing);

    await tester.tap(find.text('Movies'));
    await tester.pump();
    expect(find.byType(MainScreen), findsOneWidget);
    expect(find.byType(AboutScreen), findsNothing);
  });

  testWidgets('AC-8: the theme below MaterialApp is AppTheme', (tester) async {
    await tester.pumpWidget(_app());

    final context = tester.element(find.byType(NavigationBar));
    final theme = Theme.of(context);
    final expected = AppTheme.build().colorScheme;

    expect(theme, isA<ThemeData>());
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, expected.primary);
    expect(theme.colorScheme.onPrimary, expected.onPrimary);
  });
}
