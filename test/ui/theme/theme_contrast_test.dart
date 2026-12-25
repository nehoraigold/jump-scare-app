import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_color_scheme.dart';
import 'package:material_ui/material_ui.dart';

import 'contrast_ratio.dart';

const _scheme = AppColorScheme.dark;
const _textMinimum = 4.5;
const _measuredSignalOnBackground = 2.96;

final _surfaces = <String, Color>{
  'surface': _scheme.surface,
  'surfaceContainer': _scheme.surfaceContainer,
  'surfaceContainerHigh': _scheme.surfaceContainerHigh,
  'surfaceContainerHighest': _scheme.surfaceContainerHighest,
};

/// Every text color and the background it sits on, by name.
final _textPairs = <String, (Color, Color)>{
  for (final MapEntry(key: name, value: surface) in _surfaces.entries) ...{
    'onSurface on $name': (_scheme.onSurface, surface),
    'onSurfaceVariant on $name': (_scheme.onSurfaceVariant, surface),
  },
  'onPrimary on primary': (_scheme.onPrimary, _scheme.primary),
  'onError on error': (_scheme.onError, _scheme.error),
  'error on surface': (_scheme.error, _scheme.surface),
  'error on surfaceContainer': (_scheme.error, _scheme.surfaceContainer),
};

void main() {
  test('AC-7: every text pair reaches 4.5:1', () {
    _textPairs.forEach((pair, colors) {
      final ratio = contrastRatio(colors.$1, colors.$2);

      expect(
        ratio,
        greaterThanOrEqualTo(_textMinimum),
        reason: '$pair is ${ratio.toStringAsFixed(2)}:1',
      );
    });
  });

  test('AC-8: signal red on the background is never a text color', () {
    final ratio = contrastRatio(_scheme.primary, _scheme.surface);

    expect(ratio, lessThan(_textMinimum));
    // The spec's #B3202A measures 2.96:1, just under the 3:1 component
    // threshold. Pinned so any palette change here is a conscious one; the
    // designer decides on the PR whether to keep it.
    expect(ratio, closeTo(_measuredSignalOnBackground, 0.01));
  });
}
