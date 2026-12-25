import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/components/app_header.dart';
import 'package:jump_scare_app/ui/components/playback_control.dart';
import 'package:jump_scare_app/ui/components/primary_action_button.dart';
import 'package:jump_scare_app/ui/theme/app_spacing.dart';
import 'package:jump_scare_app/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

const _surfaceSize = Size(360, 160);

final _cases = <String, (Widget, double)>{
  'primary_action_button': (
    PrimaryActionButton(label: 'Start movie', onPressed: () {}),
    1.0,
  ),
  'primary_action_button_disabled': (
    const PrimaryActionButton(label: 'Start movie', onPressed: null),
    1.0,
  ),
  'primary_action_button_2x': (
    PrimaryActionButton(label: 'Start movie', onPressed: () {}),
    2.0,
  ),
  'playback_control_playing': (
    PlaybackControl(isPlaying: true, onPressed: () {}),
    1.0,
  ),
  'playback_control_paused': (
    PlaybackControl(isPlaying: false, onPressed: () {}),
    1.0,
  ),
  'app_header': (const AppHeader(), 1.0),
};

Widget _framed(Widget component, double textScale) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: AppTheme.build(),
  home: MediaQuery(
    data: MediaQueryData(
      size: _surfaceSize,
      textScaler: TextScaler.linear(textScale),
    ),
    child: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.screenEdge),
        child: Center(child: component),
      ),
    ),
  ),
);

void main() {
  for (final MapEntry(key: name, value: (component, scale)) in _cases.entries) {
    testWidgets('AC-19: $name', (tester) async {
      tester.view.physicalSize = _surfaceSize;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_framed(component, scale));

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/components/$name.png'),
      );
    });
  }
}
