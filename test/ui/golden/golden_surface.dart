import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The phone-sized surface every golden renders on unless it asks otherwise.
const goldenSurface = Size(360, 640);

const goldenPixelRatio = 1.0;

/// Fixes the test view to [surface] at [goldenPixelRatio] until the test ends,
/// so a golden never depends on the machine that renders it.
void useGoldenSurface(WidgetTester tester, {Size surface = goldenSurface}) {
  tester.view.physicalSize = surface;
  tester.view.devicePixelRatio = goldenPixelRatio;
  addTearDown(tester.view.reset);
}
