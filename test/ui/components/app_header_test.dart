import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scaredy_cat/ui/app_name.dart';
import 'package:scaredy_cat/ui/components/app_header.dart';

import '../../fakes/sample_movies.dart';
import '../app_harness.dart';
import 'component_harness.dart';

const _visibleName = 'SCAREDYCAT';
final _header = find.byType(AppHeader);

void main() {
  testWidgets('AC-15: shows the name in capitals in the display style', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader());

    final text = tester.widget<Text>(find.text(_visibleName));
    expect(text.style, appTheme(tester, _header).textTheme.displaySmall);
  });

  testWidgets('AC-16: is a heading that screen readers say in normal case', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(tester, const AppHeader());

    expect(
      tester.getSemantics(find.text(_visibleName)),
      isSemantics(label: 'ScaredyCat', isHeader: true),
    );
    semantics.dispose();
  });

  testWidgets('AC-17: has no bitmap image and fits a phone at 2x text', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader(), textScale: 2);

    expect(tester.takeException(), isNull);
    expect(
      find.descendant(of: _header, matching: find.byType(Image)),
      findsNothing,
    );
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: _header, matching: find.byType(RichText)),
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.getRect(_header).right, lessThanOrEqualTo(phoneWidth));
  });

  testWidgets('AC-20: keeps the one-word name on one line at 2x text', (
    tester,
  ) async {
    await pumpComponent(tester, const AppHeader(), textScale: 2);

    final text = find.descendant(of: _header, matching: find.byType(RichText));
    final paragraph = tester.renderObject<RenderParagraph>(text);
    final lineTops = paragraph
        .getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: _visibleName.length),
        )
        .map((box) => box.top)
        .toSet();
    expect(lineTops, hasLength(1));
    expect(tester.getRect(text).right, lessThanOrEqualTo(phoneWidth));
  });

  testWidgets('AC-18: appName is the one home of the app title', (
    tester,
  ) async {
    await AppHarness(SampleMovies.two).pump(tester);

    expect(appName, 'ScaredyCat');
    expect(tester.widget<MaterialApp>(find.byType(MaterialApp)).title, appName);
  });
}
