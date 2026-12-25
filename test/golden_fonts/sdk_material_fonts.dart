import 'dart:io';

/// The Flutter SDK's bundled Material fonts folder, found through
/// `FLUTTER_ROOT` in [environment], which `flutter test` always sets.
Directory sdkMaterialFonts(Map<String, String> environment) {
  final flutterRoot = environment['FLUTTER_ROOT'];
  if (flutterRoot == null || flutterRoot.isEmpty) {
    throw StateError(
      'FLUTTER_ROOT is not set: golden tests must run through `flutter test`.',
    );
  }
  final separator = Platform.pathSeparator;
  return Directory(
    [
      flutterRoot,
      'bin',
      'cache',
      'artifacts',
      'material_fonts',
    ].join(separator),
  );
}
