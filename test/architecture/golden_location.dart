import 'dart:io';

/// Checks that goldens are declared only through `testGolden`, and only in
/// the folder whose `flutter_test_config.dart` loads the real fonts
/// (why: #81, #24).
final class GoldenLocation {
  const GoldenLocation();

  static const goldenFolder = 'test/ui/golden/';

  /// The one file allowed to call [matcher].
  static const helper = '${goldenFolder}golden_test_case.dart';

  /// Split in two so this checker's own source never contains the tokens it
  /// searches for, and so passes its own scan.
  static const matcher =
      'matchesGolden'
      'File';
  static const declaration =
      'testGolden'
      '(';

  /// Every problem under `test/` in [projectRoot], as a path relative to it
  /// with `/` separators, followed by the token it misuses.
  List<String> problemsIn(String projectRoot) => [
    for (final (path, source) in _dartFilesUnderTest(projectRoot)) ...[
      if (path != helper && source.contains(matcher)) '$path: $matcher',
      if (_declaresGoldenOutsideFolder(path, source)) '$path: $declaration',
    ],
  ];

  bool _declaresGoldenOutsideFolder(String path, String source) =>
      path.endsWith('_test.dart') &&
      !path.startsWith(goldenFolder) &&
      source.contains(declaration);

  Iterable<(String, String)> _dartFilesUnderTest(String projectRoot) {
    final root = projectRoot.replaceAll(r'\', '/');
    return Directory('$root/test')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .map((file) => (_relative(file.path, root), file.readAsStringSync()));
  }

  String _relative(String path, String root) => path
      .replaceAll(r'\', '/')
      .substring(root.length)
      .replaceFirst(RegExp('^/'), '');
}
