import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_config.dart';

String _read(String path) => File(path).readAsStringSync();

void main() {
  test('AC-17: the hand-kept imports test is gone and the generated one is '
      'ignored by git and the analyzer', () {
    expect(File('test/tooling/coverage_imports_test.dart').existsSync(), false);
    expect(coverageImportsPath, startsWith('test/generated/'));
    expect(_read('.gitignore').split('\n'), contains('/test/generated/'));
    expect(
      _read('analysis_options.yaml'),
      contains(RegExp(r'^\s*- test/generated/\*\*$', multiLine: true)),
    );
  });

  test('AC-18: git tracks no file under test/generated/', () {
    final result = Process.runSync('git', ['ls-files', 'test/generated']);

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect('${result.stdout}'.trim(), isEmpty);
  });
}
