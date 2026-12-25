import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jump_scare_app/main.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';

import '../fakes/fake_playback_clock.dart';
import '../fakes/pending_movie_reader.dart';
import '../fakes/recording_jump_scare_alert.dart';

MyApp _app() => MyApp(
      movieReader: PendingMovieReader(),
      playbackClock: FakePlaybackClock(),
      jumpScareAlert: RecordingJumpScareAlert(),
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
