import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_type.dart';
import 'package:jump_scare_app/ui/components/jump_scare_tile.dart';
import 'package:jump_scare_app/ui/formatting/format_duration.dart';
import 'package:material_ui/material_ui.dart';

import '../../fakes/scare_at.dart';
import '../material_app_harness.dart';

const _doorSlam = JumpScare(
  time: Duration(seconds: 65),
  description: 'Door slams',
  type: JumpScareType.major,
);
const _mirror = JumpScare(
  time: Duration(seconds: 90),
  description: 'Face in the mirror',
  type: JumpScareType.minor,
);

final _doorSlamTitle = '${formatDuration(_doorSlam.time)} (major)';
final _mirrorTitle = '${formatDuration(_mirror.time)} (minor)';

Future<void> _pumpTiles(WidgetTester tester, List<JumpScare> scares) =>
    pumpInMaterialApp(
      tester,
      Column(children: [for (final scare in scares) JumpScareTile(scare)]),
    );

Future<void> _tap(WidgetTester tester, String title) async {
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

void _expectHidden(String description) {
  expect(find.text(description), findsNothing);
  expect(find.bySemanticsLabel(description), findsNothing);
}

void _expectArrow({required bool pointsUp}) {
  final up = find.byIcon(Icons.arrow_drop_up_sharp);
  final down = find.byIcon(Icons.arrow_drop_down_sharp);
  expect(up, pointsUp ? findsOneWidget : findsNothing);
  expect(down, pointsUp ? findsNothing : findsOneWidget);
}

void main() {
  testWidgets('AC-1: the title shows the formatted time and the type', (
    tester,
  ) async {
    await _pumpTiles(tester, [_doorSlam]);

    expect(find.text('0:01:05 (major)'), findsOneWidget);
  });

  testWidgets('AC-2: the description starts hidden, even from screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpTiles(tester, [_doorSlam]);

    _expectHidden(_doorSlam.description);
    semantics.dispose();
  });

  testWidgets('AC-3: tapping a collapsed tile shows the description', (
    tester,
  ) async {
    await _pumpTiles(tester, [_doorSlam]);

    await _tap(tester, _doorSlamTitle);

    expect(find.text(_doorSlam.description), findsOneWidget);
  });

  testWidgets('AC-4: tapping an expanded tile hides the description again', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpTiles(tester, [_doorSlam]);
    await _tap(tester, _doorSlamTitle);

    await _tap(tester, _doorSlamTitle);

    _expectHidden(_doorSlam.description);
    semantics.dispose();
  });

  testWidgets('AC-5: the arrow flips each time the tile expands or collapses', (
    tester,
  ) async {
    await _pumpTiles(tester, [_doorSlam]);
    _expectArrow(pointsUp: false);

    await _tap(tester, _doorSlamTitle);
    _expectArrow(pointsUp: true);

    await _tap(tester, _doorSlamTitle);
    _expectArrow(pointsUp: false);
  });

  testWidgets('AC-6: expanding one tile keeps the other hidden', (
    tester,
  ) async {
    await _pumpTiles(tester, [_doorSlam, _mirror]);

    await _tap(tester, _doorSlamTitle);

    expect(find.text(_doorSlam.description), findsOneWidget);
    expect(find.text(_mirror.description), findsNothing);
    expect(find.text(_mirrorTitle), findsOneWidget);
  });

  testWidgets('E-2: a scare at zero shows the zero time', (tester) async {
    await _pumpTiles(tester, [scareAt(Duration.zero)]);

    expect(find.text('0:00:00 (minor)'), findsOneWidget);
  });

  testWidgets('E-4: five quick taps leave the tile expanded', (tester) async {
    await _pumpTiles(tester, [_doorSlam]);

    for (var i = 0; i < 5; i++) {
      await tester.tap(find.text(_doorSlamTitle));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(_doorSlam.description), findsOneWidget);
  });
}
