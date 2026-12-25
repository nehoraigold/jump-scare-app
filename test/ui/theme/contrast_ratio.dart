import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// The WCAG 2 contrast ratio between two opaque colors, from 1 to 21.
///
/// Doesn't composite, so both colors must be opaque.
double contrastRatio(Color a, Color b) {
  final lighter = max(a.computeLuminance(), b.computeLuminance());
  final darker = min(a.computeLuminance(), b.computeLuminance());
  return (lighter + 0.05) / (darker + 0.05);
}
