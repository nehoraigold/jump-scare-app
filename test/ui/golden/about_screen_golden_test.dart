import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/screens/about_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../app_harness.dart';

const _surfaceSize = Size(360, 640);

void main() {
  testWidgets('AC-9: the About screen matches its golden', (tester) async {
    tester.view.physicalSize = _surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await AppHarness(const []).pump(tester);

    await tester.tap(find.text('About'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(AboutScreen),
      matchesGoldenFile('goldens/about_screen.png'),
    );
  });
}
