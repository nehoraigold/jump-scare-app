import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/screens/about_screen.dart';

import '../material_app_harness.dart';

void main() {
  testWidgets('AC-17: shows the About heading and the body text', (
    tester,
  ) async {
    await pumpInMaterialApp(tester, const AboutScreen());

    expect(find.text('About'), findsOneWidget);
    expect(
      find.textContaining('dragged kicking and screaming'),
      findsOneWidget,
    );
  });
}
