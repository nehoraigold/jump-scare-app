import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dartFilesUnder(String directory) => Directory(directory)
    .listSync(recursive: true)
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'));

void main() {
  test('AC-3: the global HTTP client is gone', () {
    expect(File('lib/http/client.dart').existsSync(), isFalse);
    for (final file in _dartFilesUnder('lib')) {
      expect(file.readAsStringSync(), isNot(contains('final client')),
          reason: file.path);
    }
  });

  test('AC-3: only the data layer and composition root import package:http',
      () {
    const httpFree = [
      'lib/domain',
      'lib/application',
      'lib/screens',
      'lib/components',
    ];
    for (final directory in httpFree) {
      for (final file in _dartFilesUnder(directory)) {
        expect(file.readAsStringSync(), isNot(contains('package:http')),
            reason: file.path);
      }
    }
  });

  test('the domain layer imports no Flutter and no other layer', () {
    for (final file in _dartFilesUnder('lib/domain')) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('package:flutter')), reason: file.path);
      expect(source, isNot(contains('package:jump_scare_app/')),
          reason: file.path);
      expect(source, isNot(contains("import '../")), reason: file.path);
    }
  });
}
