import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/playback_component.dart';
import 'package:material_ui/material_ui.dart';

import '../fakes/scare_at.dart';
import 'app_harness.dart';

const _watchMovie = 'Watch Movie';
const _start = '0:00:00';

final _movieA = movieWithScaresAt('Movie A', [seconds(5)]);
final _movieB = movieWithScaresAt('Movie B', [seconds(8)]);

Future<AppHarness> _openMovie(WidgetTester tester, String title) async {
  final app = AppHarness([_movieA, _movieB]);
  await app.pump(tester);
  await tester.tap(find.text(title));
  await tester.pump();
  return app;
}

Future<void> _watch(WidgetTester tester) async {
  await tester.tap(find.text(_watchMovie));
  await tester.pump();
}

void main() {
  setUp(() {
    // The test font is wider than E1234 and the timer card is a fixed 300px.
    TestWidgetsFlutterBinding
            .instance
            .platformDispatcher
            .textScaleFactorTestValue =
        0.5;
  });
  tearDown(
    () => TestWidgetsFlutterBinding.instance.platformDispatcher
        .clearTextScaleFactorTestValue(),
  );

  testWidgets('AC-34: tapping a movie opens it ready to watch', (tester) async {
    await _openMovie(tester, _movieA.title);

    expect(find.text(_watchMovie), findsOneWidget);
    expect(find.byType(PlaybackComponent), findsNothing);
  });

  testWidgets('AC-35: watching shows playback, and its toggle pauses/resumes', (
    tester,
  ) async {
    final app = await _openMovie(tester, _movieA.title);
    await _watch(tester);

    expect(find.byType(PlaybackComponent), findsOneWidget);
    expect(find.text(_start), findsOneWidget);
    expect(app.clock.isRunning, isTrue);

    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump();
    expect(app.clock.isRunning, isFalse);

    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump();
    expect(app.clock.isRunning, isTrue);
  });

  testWidgets('AC-36: passing a scare warns once', (tester) async {
    final app = await _openMovie(tester, _movieA.title);
    await _watch(tester);

    app.clock
      ..tickAt(seconds(4))
      ..tickAt(seconds(6));
    await tester.pump();

    expect(app.alert.warned, [_movieA.jumpScares.single]);
    expect(find.text('0:00:06'), findsOneWidget);
  });

  testWidgets('AC-37: another movie starts fresh after Back', (tester) async {
    final app = await _openMovie(tester, _movieA.title);
    await _watch(tester);
    app.clock.tickAt(seconds(7));
    await tester.pump();

    await tester.tap(find.byType(BackButton));
    await tester.pump();
    await tester.tap(find.text(_movieB.title));
    await tester.pump();

    expect(find.text(_watchMovie), findsOneWidget);
    expect(find.text('0:00:07'), findsNothing);
    await _watch(tester);
    expect(find.text(_start), findsOneWidget);
  });
}
