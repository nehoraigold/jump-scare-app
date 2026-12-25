import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'format_scope.dart';

const _ciPath = '.github/workflows/ci.yml';

Set<String> _dirsIn(String path) =>
    formatDirectories(File(path).readAsStringSync(), source: path);

Set<String> _ciFormatDirs() => _dirsIn(_ciPath);

Set<String> _claudeFormatDirs() => _dirsIn('CLAUDE.md');

void _writeFile(Directory root, String relativePath) =>
    File('${root.path}/$relativePath')
      ..createSync(recursive: true)
      ..writeAsStringSync('');

void main() {
  test(
    'AC-1: the CI format step checks lib, test and tool and fails on drift',
    () {
      final line = File(_ciPath)
          .readAsLinesSync()
          .singleWhere((line) => line.contains('dart format'));

      expect(line, contains('--output=none'));
      expect(line, contains('--set-exit-if-changed'));
      expect(_ciFormatDirs(), containsAll(['lib', 'test', 'tool']));
    },
  );

  test('AC-3, AC-8: CLAUDE.md formats the same directories as CI', () {
    final ci = _ciFormatDirs();
    final claude = _claudeFormatDirs();

    expect(
      claude,
      ci,
      reason: 'CLAUDE.md lists $claude but $_ciPath lists $ci',
    );
  });

  test('AC-4: the TESTING.md CI gate names the same directories as CI', () {
    expect(_dirsIn('docs/TESTING.md'), _ciFormatDirs());
  });

  test('AC-7: every top-level directory with Dart code is formatted in CI', () {
    final ci = _ciFormatDirs();
    final missing = dartTopLevelDirectories(Directory.current).difference(ci);

    expect(missing, isEmpty, reason: 'Add $missing to the format step');
    expect(
      dartFilesAtRoot(Directory.current),
      isEmpty,
      reason: 'No directory list formats Dart files at the repo root',
    );
  });

  group('formatDirectories', () {
    test('EC-1: skips flags anywhere, extra spaces and a trailing comment', () {
      const text =
          'run: dart format  --output=none lib  --set-exit-if-changed '
          'test tool   # CI fails';

      expect(formatDirectories(text, source: 'x'), {'lib', 'test', 'tool'});
    });

    test('EC-1: stops at a closing backtick', () {
      const text = '1. `dart format --set-exit-if-changed lib tool`. More';

      expect(formatDirectories(text, source: 'x'), {'lib', 'tool'});
    });

    test('EC-2: a missing command fails with a message naming the source', () {
      expect(
        () => formatDirectories('flutter analyze', source: 'ci.yml'),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('ci.yml'),
          ),
        ),
      );
    });

    test('EC-2: a command with no directory fails instead of passing', () {
      expect(
        () => formatDirectories('dart format --output=none # x', source: 'y'),
        throwsStateError,
      );
    });
  });

  group('dartTopLevelDirectories', () {
    late Directory root;

    setUp(() => root = Directory.systemTemp.createTempSync('format_scope'));
    tearDown(() => root.deleteSync(recursive: true));

    test('EC-3: ignores directories without Dart files', () {
      _writeFile(root, 'docs/README.md');
      _writeFile(root, 'lib/main.dart');

      expect(dartTopLevelDirectories(root), {'lib'});
    });

    test('EC-4: ignores hidden directories and build/', () {
      _writeFile(root, '.dart_tool/plugin.dart');
      _writeFile(root, '.github/script.dart');
      _writeFile(root, 'build/generated.dart');

      expect(dartTopLevelDirectories(root), isEmpty);
    });

    test('EC-4: ignores hidden directories below the top level', () {
      _writeFile(root, 'ios/.symlinks/plugins/p/lib/p.dart');

      expect(dartTopLevelDirectories(root), isEmpty);
    });

    test('EC-4: does not follow symlinks', () {
      _writeFile(root, '.cache/p/lib/p.dart');
      Link('${root.path}/ios/plugin')
          .createSync('${root.path}/.cache/p', recursive: true);

      expect(dartTopLevelDirectories(root), isEmpty);
    }, skip: Platform.isWindows ? 'Creating links needs extra rights' : false);

    test('EC-5: counts nested Dart files toward their top-level directory', () {
      _writeFile(root, 'tool/coverage/coverage_gate.dart');

      expect(dartTopLevelDirectories(root), {'tool'});
    });

    test('EC-6: reports Dart files at the repo root', () {
      _writeFile(root, 'stray.dart');
      _writeFile(root, 'pubspec.yaml');

      expect(dartFilesAtRoot(root), {'stray.dart'});
      expect(dartTopLevelDirectories(root), isEmpty);
    });
  });
}
