import 'dart:io';

/// Checks that golden tests live only in the folder whose
/// `flutter_test_config.dart` loads the real fonts (why: #81).
final class GoldenLocation {
  const GoldenLocation();

  static const goldenFolder = 'test/ui/golden/';

  /// Split in two so this checker's own source never contains the matcher
  /// it searches for, and so passes its own scan.
  static const matcher =
      'matchesGolden'
      'File';

  /// Every `*_test.dart` under `test/` in [projectRoot] that uses [matcher]
  /// outside [goldenFolder], relative to [projectRoot] with `/` separators.
  List<String> problemsIn(String projectRoot) {
    final root = projectRoot.replaceAll(r'\', '/');
    return Directory('$root/test')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('_test.dart'))
        .where((file) => file.readAsStringSync().contains(matcher))
        .map((file) => file.path.replaceAll(r'\', '/').substring(root.length))
        .map((path) => path.replaceFirst(RegExp('^/'), ''))
        .where((path) => !path.startsWith(goldenFolder))
        .toList();
  }
}
