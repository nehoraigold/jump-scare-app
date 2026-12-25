import 'dart:io';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:jump_scare_app/application/playback_controller.dart';
import 'package:jump_scare_app/components/playback_component.dart';
import 'package:jump_scare_app/domain/movie.dart';

import '../../fakes/fake_playback_clock.dart';
import '../../fakes/recording_jump_scare_alert.dart';

const _timerFontFamily = 'E1234';
const _timerFontAssets = ['fonts/E1234.ttf', 'fonts/E1234-Italic.ttf'];

Future<void> _pumpPlayback(WidgetTester tester) {
  // The test font is wider than E1234 and the timer card is a fixed 300px,
  // so at full scale the row overflows. This test only checks the font family.
  tester.platformDispatcher.textScaleFactorTestValue = 0.5;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  return tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => PlaybackController(
        selection: ValueNotifier<Movie?>(null),
        clock: FakePlaybackClock(),
        alert: RecordingJumpScareAlert(),
      ),
      child: const MaterialApp(home: Scaffold(body: PlaybackComponent())),
    ),
  );
}

void main() {
  group('AC-3: timer font comes from the bundled E1234 asset', () {
    testWidgets('AC-3: the playback timer text uses the E1234 font family', (
      tester,
    ) async {
      await _pumpPlayback(tester);

      final timer = tester.widget<Text>(find.text('0:00:00'));

      expect(timer.style?.fontFamily, _timerFontFamily);
    });

    test('AC-3: pubspec.yaml declares E1234 with both bundled assets', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();

      expect(pubspec, contains('- family: $_timerFontFamily'));
      for (final asset in _timerFontAssets) {
        expect(pubspec, contains('- asset: $asset'));
      }
    });

    test('AC-3: the E1234 font asset files exist on disk', () {
      for (final asset in _timerFontAssets) {
        expect(File(asset).existsSync(), isTrue, reason: '$asset is missing');
      }
    });
  });
}
