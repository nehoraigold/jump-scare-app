import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/movie_card.dart';
import 'package:jump_scare_app/ui/components/movie_search_field.dart';
import 'package:jump_scare_app/ui/components/section_heading.dart';
import 'package:jump_scare_app/ui/theme/app_radius.dart';
import 'package:jump_scare_app/ui/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/sample_movies.dart';
import 'component_harness.dart';

void main() {
  test('AC-23: the search field height is a 56 dp token', () {
    expect(AppSizes.searchFieldHeight, 56);
  });

  testWidgets('AC-24: the card sits on surface with an outline and radius', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      MovieCard(movie: SampleMovies.haunting, onTap: () {}),
    );
    final colors = appTheme(tester, find.byType(MovieCard)).colorScheme;

    final tile = tester.widget<ListTile>(find.byType(ListTile));
    final shape = tile.shape! as RoundedRectangleBorder;
    expect(tile.tileColor, colors.surfaceContainer);
    expect(shape.side.color, colors.outline);
    expect(shape.borderRadius, BorderRadius.circular(AppRadius.card));
  });

  testWidgets('AC-24: the search field is on surfaceHigh and 56 high', (
    tester,
  ) async {
    await pumpComponent(tester, MovieSearchField(onChanged: (_) {}));
    final colors = appTheme(tester, find.byType(SearchBar)).colorScheme;

    final bar = tester.widget<SearchBar>(find.byType(SearchBar));
    expect(bar.backgroundColor?.resolve({}), colors.surfaceContainerHighest);
    expect(
      tester.getSize(find.byType(SearchBar)).height,
      greaterThanOrEqualTo(AppSizes.searchFieldHeight),
    );
    expect(find.text(MovieSearchField.hint), findsOneWidget);
  });

  testWidgets('AC-13: the heading is upper case but read as written', (
    tester,
  ) async {
    await pumpComponent(tester, const SectionHeading('All movies'));

    expect(find.text('ALL MOVIES'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(SectionHeading)),
      matchesSemantics(label: 'All movies', isHeader: true),
    );
  });

  testWidgets('a forwarded keystroke reaches onChanged', (tester) async {
    final typed = <String>[];
    await pumpComponent(tester, MovieSearchField(onChanged: typed.add));

    await tester.enterText(find.byType(SearchBar), 'alien');

    expect(typed, ['alien']);
  });
}
