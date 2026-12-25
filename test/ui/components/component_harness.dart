import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

const phoneWidth = 360.0;
const _phoneSurface = Size(phoneWidth, 640);

/// Pumps [component] at the top of a 360 dp wide phone, in a [MaterialApp]
/// with the app's theme and no providers, since components take everything
/// through their constructors.
///
/// The component gets loose constraints, so it picks its own size.
Future<void> pumpComponent(
  WidgetTester tester,
  Widget component, {
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = _phoneSurface;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.build(),
      home: Scaffold(
        body: Align(alignment: Alignment.topCenter, child: component),
      ),
    ),
  );
}

ThemeData appTheme(WidgetTester tester, Finder finder) =>
    Theme.of(tester.element(finder));
