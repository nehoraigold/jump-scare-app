import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/screens/movie_screen.dart';
import 'package:jump_scare_app/ui/screens/ready_screen.dart';

/// From an open Movie screen, taps Watch Movie and then Start on the Ready
/// screen, and waits until the Movie screen shows the running timer.
Future<void> watchMovie(WidgetTester tester) async {
  await openReadyScreen(tester);
  await tester.tap(find.text(ReadyScreen.startLabel));
  await tester.pumpAndSettle();
}

/// From an open Movie screen, taps Watch Movie and waits for the Ready
/// screen.
Future<void> openReadyScreen(WidgetTester tester) async {
  await tester.tap(find.text(MovieScreen.watchLabel));
  await tester.pumpAndSettle();
}
