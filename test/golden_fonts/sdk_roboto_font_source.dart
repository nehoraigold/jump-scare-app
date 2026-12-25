import 'dart:io';

import 'package:flutter/services.dart';

import 'font_source.dart';

/// Reads the Roboto files that ship with the Flutter SDK, so their version
/// follows the pinned toolchain and no font binaries are committed.
final class SdkRobotoFontSource implements FontSource {
  const SdkRobotoFontSource(this.materialFonts);

  static const family = 'Roboto';

  static final _robotoFile = RegExp(r'(^|[/\\])Roboto-[^/\\]*\.ttf$');

  final Directory materialFonts;

  @override
  Future<Map<String, List<ByteData>>> read() async {
    final files = _robotoFiles();
    if (files.isEmpty) {
      throw StateError('No Roboto-*.ttf files in ${materialFonts.path}.');
    }
    return {
      family: [
        for (final file in files)
          ByteData.sublistView(await file.readAsBytes()),
      ],
    };
  }

  List<File> _robotoFiles() {
    if (!materialFonts.existsSync()) {
      throw StateError('Font directory ${materialFonts.path} does not exist.');
    }
    return materialFonts
        .listSync()
        .whereType<File>()
        .where((file) => _robotoFile.hasMatch(file.path))
        .toList();
  }
}
