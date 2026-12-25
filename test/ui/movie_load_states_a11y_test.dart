import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/movie_load_failure.dart';
import 'package:jump_scare_app/ui/components/movie_list_loading_view.dart';
import 'package:jump_scare_app/ui/components/primary_action_button.dart';
import 'package:jump_scare_app/ui/formatting/movie_load_failure_message.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/fake_movie_reader.dart';
import '../fakes/pending_movie_reader.dart';
import 'main_screen_harness.dart';

final _network = MovieLoadFailureMessage.of(const MovieNetworkFailure());

Future<void> _pumpFailed(WidgetTester tester) async {
  await tester.pumpWidget(
    MainScreenHarness(FakeMovieReader.failing(const MovieNetworkFailure())),
  );
  await tester.pump();
}

bool _isExcludedFromSemantics(WidgetTester tester, Finder finder) => tester
    .widgetList<ExcludeSemantics>(
      find.ancestor(of: finder, matching: find.byType(ExcludeSemantics)),
    )
    .any((widget) => widget.excluding);

void main() {
  testWidgets('AC-7: title and detail are one live region; icon is hidden', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpFailed(tester);

    expect(
      tester.getSemantics(find.text(_network.title)),
      isSemantics(
        label: '${_network.title}\n${_network.detail}',
        isLiveRegion: true,
      ),
    );
    expect(_isExcludedFromSemantics(tester, find.byIcon(_network.icon)), true);
    semantics.dispose();
  });

  testWidgets('AC-8: Try again is a PrimaryActionButton of at least 48 dp', (
    tester,
  ) async {
    await _pumpFailed(tester);

    final size = tester.getSize(find.byType(PrimaryActionButton));

    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('AC-9: loading shows a primary spinner and one muted line', (
    tester,
  ) async {
    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));
    final spinner = find.byType(CircularProgressIndicator);
    final colors = Theme.of(tester.element(spinner)).colorScheme;

    expect(
      tester.widget<CircularProgressIndicator>(spinner).color,
      colors.primary,
    );
    final texts = tester.widgetList<Text>(find.byType(Text)).toList();
    expect(texts, hasLength(1));
    expect(texts.single.data, MovieListLoadingView.message);
    expect(texts.single.style?.color, colors.onSurfaceVariant);
    expect(find.byType(PrimaryActionButton), findsNothing);
  });

  testWidgets('AC-10: the loading message is a live region, spinner hidden', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MainScreenHarness(PendingMovieReader()));

    expect(
      tester.getSemantics(find.text(MovieListLoadingView.message)),
      isSemantics(label: MovieListLoadingView.message, isLiveRegion: true),
    );
    final spinner = find.byType(CircularProgressIndicator);
    expect(_isExcludedFromSemantics(tester, spinner), true);
    semantics.dispose();
  });
}
