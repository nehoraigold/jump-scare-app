import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/ui/components/movie_load_error_view.dart';
import 'package:jump_scare_app/ui/screens/about_screen.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:jump_scare_app/ui/screens/movies_screen.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/fake_movie_reader.dart';
import '../main_screen_harness.dart';
import '../material_app_harness.dart';

void main() {
  testWidgets('#52 AC-6: AboutScreen pads with screenEdge and xl', (
    tester,
  ) async {
    await pumpInMaterialApp(tester, const AboutScreen());

    final scrollView = tester.widget<SingleChildScrollView>(
      find.descendant(
        of: find.byType(AboutScreen),
        matching: find.byType(SingleChildScrollView),
      ),
    );

    expect(
      scrollView.padding,
      const EdgeInsets.fromLTRB(
        AppSpacing.screenEdge,
        AppSpacing.xl,
        AppSpacing.screenEdge,
        AppSpacing.xl,
      ),
    );
  });

  testWidgets('AC-5b: MovieScreen keeps its 20 padding', (tester) async {
    await pumpInMaterialApp(tester, const MovieScreen(testMovie));

    final padding = tester.widget<Padding>(
      find
          .ancestor(of: find.byType(ListView), matching: find.byType(Padding))
          .first,
    );

    expect(padding.padding, const EdgeInsets.all(20));
  });

  testWidgets('AC-5b and E-9: the load error shows a 48px icon', (
    tester,
  ) async {
    await tester.pumpWidget(
      MainScreenHarness(FakeMovieReader.failing(const MovieNetworkFailure())),
    );
    await tester.pump();

    final icon = tester.widget<Icon>(
      find.descendant(
        of: find.byType(MovieLoadErrorView),
        matching: find.byType(Icon),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(icon.size, 48);
  });

  testWidgets('E-9: an empty movie list still renders', (tester) async {
    await tester.pumpWidget(MainScreenHarness(FakeMovieReader.returning([])));
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.byType(MoviesScreen), findsOneWidget);
    expect(find.text(MoviesScreen.emptyTitle), findsOneWidget);
  });
}
