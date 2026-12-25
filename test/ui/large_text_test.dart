import 'package:flutter_test/flutter_test.dart';

import '../fakes/scare_at.dart';
import 'app_harness.dart';

final _movie = movieWithScaresAt('The Haunting', [seconds(5)]);

void _useLargeText(WidgetTester tester) {
  tester.platformDispatcher.textScaleFactorTestValue = 2.0;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testWidgets('E-2: the movie list renders at 2x text without overflow', (
    tester,
  ) async {
    _useLargeText(tester);

    await AppHarness([_movie]).pump(tester);

    expect(tester.takeException(), isNull);
    expect(find.text(_movie.title), findsOneWidget);
  });

  testWidgets('E-2: the movie screen renders at 2x text without overflow', (
    tester,
  ) async {
    _useLargeText(tester);
    final app = AppHarness([_movie]);
    await app.pump(tester);

    await app.openMovie(tester, _movie.title);

    expect(tester.takeException(), isNull);
    expect(find.text('Watch Movie'), findsOneWidget);
  });
}
