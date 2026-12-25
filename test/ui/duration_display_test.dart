// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/components/jump_scare_tile.dart';
import 'package:jump_scare_app/components/playback_component.dart';
import 'package:provider/provider.dart';

import '../application/playback_rig.dart';
import '../fakes/sample_movies.dart';

void main() {
  testWidgets('AC-6: a jump scare at 10 minutes shows as 0:10:00', (
    tester,
  ) async {
    final scare = SampleMovies.haunting.jumpScares.single;

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: JumpScareTile(scare))),
    );

    expect(find.text('0:10:00 (minor)'), findsOneWidget);
  });

  testWidgets('AC-6: the playback timer shows the current time as h:mm:ss', (
    tester,
  ) async {
    // The test font is wider than E1234 and the timer card is a fixed 300px.
    tester.platformDispatcher.textScaleFactorTestValue = 0.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final rig = PlaybackRig(SampleMovies.haunting)
      ..playThrough([const Duration(hours: 1, minutes: 2, seconds: 3)]);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: rig.controller,
        child: const MaterialApp(home: Scaffold(body: PlaybackComponent())),
      ),
    );

    expect(find.text('1:02:03'), findsOneWidget);
  });
}
