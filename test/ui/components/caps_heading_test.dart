import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/app_header.dart';
import 'package:jump_scare_app/ui/components/caps_heading.dart';
import 'package:jump_scare_app/ui/components/section_heading.dart';
import 'package:material_ui/material_ui.dart';

import 'component_harness.dart';

Future<void> _expectHeading(
  WidgetTester tester, {
  required String visible,
  required String spoken,
}) async {
  final semantics = tester.ensureSemantics();
  expect(find.text(visible), findsOneWidget);
  expect(
    tester.getSemantics(find.text(visible)),
    isSemantics(label: spoken, isHeader: true),
  );
  expect(find.bySemanticsLabel(spoken), findsOneWidget);
  semantics.dispose();
}

void main() {
  testWidgets('AC-1: upper-cases only the visible text', (tester) async {
    await pumpComponent(tester, const CapsHeading('Jump scares'));

    expect(find.text('JUMP SCARES'), findsOneWidget);
    expect(find.text('Jump scares'), findsNothing);
  });

  testWidgets('AC-2: is a heading read as written', (tester) async {
    await pumpComponent(tester, const CapsHeading('Jump scares'));

    await _expectHeading(tester, visible: 'JUMP SCARES', spoken: 'Jump scares');
  });

  testWidgets('AC-3: passes the given style to the text', (tester) async {
    const style = TextStyle(fontSize: 31);
    await pumpComponent(tester, const CapsHeading('x', style: style));

    expect(tester.widget<Text>(find.text('X')).style, style);
  });

  testWidgets('AC-3: with no style the text style is null', (tester) async {
    await pumpComponent(tester, const CapsHeading('x'));

    expect(tester.takeException(), isNull);
    expect(tester.widget<Text>(find.text('X')).style, isNull);
  });

  testWidgets('AC-6: AppHeader delegates to CapsHeading', (tester) async {
    await pumpComponent(tester, const AppHeader());

    expect(
      find.descendant(
        of: find.byType(AppHeader),
        matching: find.byType(CapsHeading),
      ),
      findsOneWidget,
    );
    await _expectHeading(
      tester,
      visible: 'JUMP SCARE ALERT',
      spoken: 'Jump Scare Alert',
    );
  });

  testWidgets('AC-6: SectionHeading delegates to CapsHeading', (tester) async {
    await pumpComponent(tester, const SectionHeading('All movies'));

    expect(
      find.descendant(
        of: find.byType(SectionHeading),
        matching: find.byType(CapsHeading),
      ),
      findsOneWidget,
    );
    await _expectHeading(tester, visible: 'ALL MOVIES', spoken: 'All movies');
  });

  testWidgets('E-1: an empty heading builds without error', (tester) async {
    await pumpComponent(tester, const CapsHeading(''));

    expect(tester.takeException(), isNull);
    expect(find.byType(CapsHeading), findsOneWidget);
  });

  testWidgets('E-2: digits and punctuation are kept', (tester) async {
    await pumpComponent(tester, const CapsHeading('Top 10!'));

    await _expectHeading(tester, visible: 'TOP 10!', spoken: 'Top 10!');
  });
}
