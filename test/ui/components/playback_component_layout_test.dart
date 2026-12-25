import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../app_harness.dart';

final _movie = movieWithScaresAt('Movie A', [seconds(5), seconds(8)]);

Finder _inPlayback(Finder matching) =>
    find.descendant(of: find.byType(PlaybackComponent), matching: matching);

/// Opens [_movie] in the full app and starts watching it.
Future<AppHarness> _watch(WidgetTester tester) async {
  // The test font is wider than E1234 and the timer card is a fixed 300px.
  tester.platformDispatcher.textScaleFactorTestValue = 0.5;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final app = AppHarness([_movie]);
  await app.pump(tester);
  await app.openMovie(tester, _movie.title);
  await tester.tap(find.text('Watch Movie'));
  await tester.pump();
  return app;
}

void _expectTimerStyle(WidgetTester tester, String shown) {
  final timer = tester.widget<Text>(find.text(shown));
  final scheme = Theme.of(tester.element(find.text(shown))).colorScheme;

  expect(timer.style?.fontFamily, 'E1234', reason: shown);
  expect(timer.style?.color, scheme.onPrimary, reason: shown);
}

Color? _toggleColor(WidgetTester tester) {
  final ink = tester.widget<Ink>(_inPlayback(find.byType(Ink)));
  return (ink.decoration! as ShapeDecoration).color;
}

ColorScheme _scheme(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(PlaybackComponent))).colorScheme;

BoxDecoration _panelDecoration(WidgetTester tester) {
  final panel = tester.widget<Container>(
    _inPlayback(
      find.byWidgetPredicate(
        (widget) => widget is Container && widget.decoration is BoxDecoration,
      ),
    ),
  );
  return panel.decoration! as BoxDecoration;
}

void main() {
  testWidgets('AC-5b: the timer panel keeps its layout on the new radius', (
    tester,
  ) async {
    await _watch(tester);

    final sized = tester.widget<FractionallySizedBox>(
      _inPlayback(find.byType(FractionallySizedBox)),
    );
    final panel = tester.widget<Container>(
      _inPlayback(
        find.byWidgetPredicate(
          (widget) => widget is Container && widget.decoration is BoxDecoration,
        ),
      ),
    );
    final padding = tester.widget<Padding>(
      find
          .ancestor(of: find.text('0:00:00'), matching: find.byType(Padding))
          .first,
    );

    expect(sized.widthFactor, 0.9);
    expect(panel.constraints, const BoxConstraints.tightFor(width: 300));
    expect(_panelDecoration(tester).borderRadius, BorderRadius.circular(12));
    expect(padding.padding, const EdgeInsets.all(20));
  });

  testWidgets('AC-10: the panel has no shadow and a bone toggle, red icon', (
    tester,
  ) async {
    await _watch(tester);
    final scheme = _scheme(tester);

    final button = tester.widget<IconButton>(
      _inPlayback(find.byType(IconButton)),
    );

    expect(_panelDecoration(tester).boxShadow, isNull);
    expect(_toggleColor(tester), scheme.onPrimary);
    expect(button.color, scheme.primary);
  });

  testWidgets('AC-10: tapping the toggle pauses and resumes as before', (
    tester,
  ) async {
    final app = await _watch(tester);

    await tester.tap(_inPlayback(find.byIcon(Icons.pause)));
    await tester.pump();
    expect(app.clock.isRunning, isFalse);

    await tester.tap(_inPlayback(find.byIcon(Icons.play_arrow)));
    await tester.pump();
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('E-6: the countdown keeps its font at 0, a scare and the last', (
    tester,
  ) async {
    final app = await _watch(tester);
    _expectTimerStyle(tester, '0:00:00');

    app.clock.tickAt(seconds(5));
    await tester.tap(_inPlayback(find.byIcon(Icons.pause)));
    await tester.pump();
    _expectTimerStyle(tester, '0:00:05');

    await tester.tap(_inPlayback(find.byIcon(Icons.play_arrow)));
    app.clock.tickAt(seconds(8));
    await tester.pump();
    _expectTimerStyle(tester, '0:00:08');
  });

  testWidgets('E-8: five rapid toggles leave a consistent, bone toggle', (
    tester,
  ) async {
    final app = await _watch(tester);

    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(_inPlayback(find.byType(IconButton)));
    }
    await tester.pump();

    expect(app.clock.isRunning, isFalse);
    expect(_inPlayback(find.byIcon(Icons.play_arrow)), findsOneWidget);
    expect(_toggleColor(tester), _scheme(tester).onPrimary);
  });
}
