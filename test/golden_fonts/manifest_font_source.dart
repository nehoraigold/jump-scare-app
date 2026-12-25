import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'font_source.dart';

/// Reads every font family the app declares, through `FontManifest.json` in
/// [bundle].
final class ManifestFontSource implements FontSource {
  const ManifestFontSource(this.bundle);

  static const manifestKey = 'FontManifest.json';

  final AssetBundle bundle;

  @override
  Future<Map<String, List<ByteData>>> read() async {
    final families =
        jsonDecode(await _loadString(manifestKey)) as List<Object?>;
    final fonts = <String, List<ByteData>>{};
    for (final family in families.cast<Map<String, Object?>>()) {
      fonts[family['family']! as String] = await _loadFamily(family);
    }
    return fonts;
  }

  Future<List<ByteData>> _loadFamily(Map<String, Object?> family) {
    final entries = (family['fonts']! as List<Object?>)
        .cast<Map<String, Object?>>();
    return Future.wait([
      for (final entry in entries) _load(entry['asset']! as String),
    ]);
  }

  Future<String> _loadString(String key) async =>
      utf8.decode((await _load(key)).buffer.asUint8List());

  Future<ByteData> _load(String key) async {
    try {
      return await bundle.load(key);
    } on FlutterError {
      throw StateError('Font asset "$key" is missing from the asset bundle.');
    }
  }
}
