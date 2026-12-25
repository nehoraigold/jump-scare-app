import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import 'golden_frame.dart';

Future<BuildContext> _pumpFrame(WidgetTester tester, GoldenFrame frame) async {
  await tester.pumpWidget(frame);
  return tester.element(find.byKey(_childKey));
}

const _childKey = Key('child');
const _child = SizedBox(key: _childKey);

void main() {
  testWidgets('AC-13: the child sees the requested text scale', (tester) async {
    final context = await _pumpFrame(
      tester,
      const GoldenFrame(_child, textScale: 2.0),
    );

    expect(MediaQuery.textScalerOf(context), const TextScaler.linear(2.0));
  });

  testWidgets('AC-13: the text scale defaults to 1.0', (tester) async {
    final context = await _pumpFrame(tester, const GoldenFrame(_child));

    expect(MediaQuery.textScalerOf(context), TextScaler.noScaling);
  });

  testWidgets('AC-13: the real theme, no debug banner, inside a Scaffold', (
    tester,
  ) async {
    final context = await _pumpFrame(tester, const GoldenFrame(_child));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.debugShowCheckedModeBanner, isFalse);
    expect(Theme.of(context).colorScheme, AppTheme.build().colorScheme);
    expect(Scaffold.maybeOf(context), isNotNull);
  });
}
