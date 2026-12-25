import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'golden_surface.dart';

late Size _defaultSize;
late double _defaultRatio;

// The tests run in order: the last one checks the teardown of the others.
void main() {
  testWidgets('AC-14: the surface is 360×640 at pixel ratio 1.0', (
    tester,
  ) async {
    _defaultSize = tester.view.physicalSize;
    _defaultRatio = tester.view.devicePixelRatio;

    useGoldenSurface(tester);

    expect(tester.view.physicalSize, const Size(360, 640));
    expect(tester.view.devicePixelRatio, 1.0);
  });

  testWidgets('AC-14: a custom surface overrides the size only', (
    tester,
  ) async {
    useGoldenSurface(tester, surface: const Size(360, 120));

    expect(tester.view.physicalSize, const Size(360, 120));
    expect(tester.view.devicePixelRatio, goldenPixelRatio);
  });

  testWidgets('AC-14: the next test sees the default view again', (
    tester,
  ) async {
    expect(tester.view.physicalSize, _defaultSize);
    expect(tester.view.devicePixelRatio, _defaultRatio);
    expect(_defaultSize, isNot(goldenSurface));
  });
}
