import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jump_scare_app/app_state.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_type.dart';
import 'package:jump_scare_app/domain/movie.dart';

final testMovie = Movie(
  title: 'The Haunting',
  jumpScares: [
    JumpScare(
      time: const Duration(seconds: 5),
      description: 'Door slams',
      type: JumpScareType.major,
    ),
  ],
);

/// Pumps [child] inside a `material_ui` [MaterialApp] backed by [appState].
///
/// The test font is wider than the bundled E1234 font and the playback card
/// is a fixed 300px wide, so the text is scaled down to keep it from
/// overflowing.
Future<void> pumpInMaterialApp(
  WidgetTester tester,
  Widget child, {
  AppState? appState,
}) {
  tester.platformDispatcher.textScaleFactorTestValue = 0.5;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  return tester.pumpWidget(
    ChangeNotifierProvider<AppState>(
      create: (_) => appState ?? AppState(),
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
}
