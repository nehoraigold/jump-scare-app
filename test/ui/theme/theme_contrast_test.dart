import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/theme/app_color_scheme.dart';
import 'package:material_ui/material_ui.dart';

import 'contrast_ratio.dart';

const _scheme = AppColorScheme.dark;
const _textMinimum = 4.5;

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
  'primary on surface': (_scheme.primary, _scheme.surface),
  'primary on surfaceContainer': (_scheme.primary, _scheme.surfaceContainer),
  'primary on surfaceContainerHighest': (
    _scheme.primary,
    _scheme.surfaceContainerHighest,
  ),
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

  test('#110 AC-12: the status card warning text reaches 4.5:1', () {
    final ratio = contrastRatio(_scheme.error, _scheme.surfaceContainer);

    expect(ratio, greaterThanOrEqualTo(_textMinimum));
  });

  test('AC-8: the accent can be text and a component border', () {
    final ratio = contrastRatio(_scheme.primary, _scheme.surface);

    expect(ratio, greaterThanOrEqualTo(_textMinimum));
  });

  test('AC-3b: white text on the accent fails 4.5:1, so onAccent is dark', () {
    const white = Color(0xFFFFFFFF);

    expect(contrastRatio(white, _scheme.primary), lessThan(_textMinimum));
    expect(
      contrastRatio(_scheme.onPrimary, _scheme.primary),
      greaterThanOrEqualTo(_textMinimum),
    );
  });
}
