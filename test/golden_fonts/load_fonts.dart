import 'package:flutter/services.dart';

import 'font_source.dart';

/// Registers every family from [sources] with the engine, so text drawn in
/// that family uses its real glyphs instead of the test font.
Future<void> loadFonts(Iterable<FontSource> sources) async {
  for (final source in sources) {
    final families = await source.read();
    for (final MapEntry(key: family, value: files) in families.entries) {
      final loader = FontLoader(family);
      for (final file in files) {
        loader.addFont(Future.value(file));
      }
      await loader.load();
    }
  }
}
