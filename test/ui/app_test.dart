import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jump_scare_app/main.dart';

import '../fakes/pending_movie_reader.dart';

void main() {
  testWidgets('AC-7: the app root builds and shows the home screen', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(movieReader: PendingMovieReader()));

    expect(tester.takeException(), isNull);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
  });

  testWidgets('AC-8: the theme below MaterialApp is the one set in main.dart', (
    tester,
  ) async {
    await tester.pumpWidget(MyApp(movieReader: PendingMovieReader()));

    final context = tester.element(find.byType(NavigationBar));
    final theme = Theme.of(context);
    final expected = ColorScheme.fromSeed(seedColor: Colors.greenAccent);

    expect(theme, isA<ThemeData>());
    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, expected.primary);
    expect(theme.colorScheme.onPrimary, expected.onPrimary);
  });
}
