import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';
import '../small_test_text.dart';

final _movie = movieWithScaresAt('The Haunting', [seconds(5)]);

/// What a screen reader announces for [node]: its label, or else the tooltip
/// that `IconButton.tooltip` and `BackButton` put in the semantics tree.
String _spokenName(SemanticsNode node) =>
    node.label.isNotEmpty ? node.label : node.tooltip;

List<String> _iconButtonNames(WidgetTester tester) => [
  for (final button in find.byType(IconButton).evaluate())
    _spokenName(tester.getSemantics(find.byWidget(button.widget))),
];

Future<void> _openMovie(WidgetTester tester) async {
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
}

void main() {
  useSmallTestText();

  testWidgets('AC-24: every icon button on the idle movie screen is labeled', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openMovie(tester);

    final names = _iconButtonNames(tester);

    expect(names, isNotEmpty);
    expect(names, everyElement(isNotEmpty));
    semantics.dispose();
  });

  testWidgets('AC-24: every icon button while playing is labeled', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openMovie(tester);

    await tester.tap(find.text('Watch Movie'));
    await tester.pump();

    final names = _iconButtonNames(tester);
    expect(names, everyElement(isNotEmpty));
    expect(names, contains(PlaybackComponent.pauseLabel));
    semantics.dispose();
  });

  testWidgets('AC-24: the play/pause button reads Pause, then Play', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _openMovie(tester);
    await tester.tap(find.text('Watch Movie'));
    await tester.pump();

    await tester.tap(find.byTooltip(PlaybackComponent.pauseLabel));
    await tester.pump();

    expect(_iconButtonNames(tester), contains(PlaybackComponent.playLabel));
    expect(find.byTooltip(PlaybackComponent.pauseLabel), findsNothing);
    semantics.dispose();
  });
}
