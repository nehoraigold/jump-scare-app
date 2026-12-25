import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/jump_scare_tile.dart';
import 'package:jump_scare_app/ui/components/movie_card.dart';
import 'package:jump_scare_app/ui/components/movie_list_loading_view.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:jump_scare_app/ui/screens/about_screen.dart';
import 'package:jump_scare_app/ui/screens/main_screen.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:jump_scare_app/ui/screens/movies_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/pending_movie_reader.dart';
import 'main_screen_harness.dart';
import 'material_app_harness.dart';

Future<void> _expectRendersCleanly(
  WidgetTester tester,
  Widget widget,
  Finder visible,
) async {
  await pumpInMaterialApp(tester, widget);

  expect(tester.takeException(), isNull);
  expect(visible, findsWidgets);
}

void main() {
  group('AC-9: every screen and component renders inside material_ui', () {
    testWidgets('AC-9: MainScreen', (tester) async {
      await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));

      expect(tester.takeException(), isNull);
      expect(find.byType(MainScreen), findsOneWidget);
      expect(find.text(MovieListLoadingView.message), findsOneWidget);
    });

    testWidgets('AC-9: MoviesScreen', (tester) async {
      await _expectRendersCleanly(
        tester,
        const MoviesScreen([testMovie]),
        find.text(testMovie.title),
      );
    });

    testWidgets('AC-9: MoviesScreen with no movies', (tester) async {
      await _expectRendersCleanly(
        tester,
        const MoviesScreen([]),
        find.text(MoviesScreen.emptyTitle),
      );
    });

    testWidgets('AC-9: MovieScreen', (tester) async {
      await _expectRendersCleanly(
        tester,
        const MovieScreen(testMovie),
        find.text('Watch Movie'),
      );
    });

    testWidgets('AC-9: AboutScreen', (tester) async {
      await _expectRendersCleanly(
        tester,
        const AboutScreen(),
        find.text('About'),
      );
    });

    testWidgets('AC-9: MovieCard', (tester) async {
      await _expectRendersCleanly(
        tester,
        MovieCard(movie: testMovie, onTap: () {}),
        find.text(testMovie.title),
      );
    });

    testWidgets('AC-9: JumpScareTile', (tester) async {
      await _expectRendersCleanly(
        tester,
        JumpScareTile(testMovie.jumpScares.first),
        find.text('0:00:05 (major)'),
      );
    });

    testWidgets('AC-9: PlaybackComponent', (tester) async {
      await _expectRendersCleanly(
        tester,
        const PlaybackComponent(),
        find.text('0:00:00'),
      );
    });
  });
}
