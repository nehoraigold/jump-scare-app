import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _dartFilesUnder(String directory) =>
    Directory(directory)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

void main() {
  test('AC-3: the global HTTP client is gone', () {
    expect(File('lib/http/client.dart').existsSync(), isFalse);
    for (final file in _dartFilesUnder('lib')) {
      expect(
        file.readAsStringSync(),
        isNot(contains('final client')),
        reason: file.path,
      );
    }
  });

  test(
    'AC-3: only the data layer and composition root import package:http',
    () {
      const httpFree = [
        'lib/domain',
        'lib/application',
        'lib/screens',
        'lib/components',
      ];
      for (final directory in httpFree) {
        for (final file in _dartFilesUnder(directory)) {
          expect(
            file.readAsStringSync(),
            isNot(contains('package:http')),
            reason: file.path,
          );
        }
      }
    },
  );

  test('AC-7: dead code and the unused english_words package are gone', () {
    expect(File('lib/screens/watch_movie_screen.dart').existsSync(), isFalse);
    expect(File('lib/utils/utils.dart').existsSync(), isFalse);
    expect(
      File('pubspec.yaml').readAsStringSync(),
      isNot(contains('english_words')),
    );
    expect(
      File('pubspec.lock').readAsStringSync(),
      isNot(contains('english_words')),
    );
    for (final file in _dartFilesUnder('lib')) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('utils/utils.dart')), reason: file.path);
      expect(source, isNot(contains('english_words')), reason: file.path);
    }
  });

  test('AC-8: formatDuration is the only duration formatter', () {
    const home = 'lib/ui/formatting/format_duration.dart';
    final definition = RegExp(r'^String formatDuration\(', multiLine: true);
    // The old copies trimmed Duration.toString()'s 7-character microsecond
    // suffix, sometimes across two statements.
    final microsecondTrim = RegExp(r'\.substring\(0, \w+\.length - 7\)');
    for (final file in _dartFilesUnder('lib')) {
      final source = file.readAsStringSync();
      expect(
        source,
        isNot(contains('.toString().substring')),
        reason: file.path,
      );
      expect(source, isNot(contains(microsecondTrim)), reason: file.path);
      expect(source, isNot(contains('durationToString')), reason: file.path);
      final definesFormatter = definition.hasMatch(source);
      expect(definesFormatter, file.path.endsWith(home), reason: file.path);
    }
  });

  test('AC-25: only the composition root knows where movies come from', () {
    const sourceAgnostic = [
      'lib/domain',
      'lib/application',
      'lib/ui',
      'lib/screens',
      'lib/components',
    ];
    const sourceDetails = [
      'bundled_movie_reader.dart',
      'http_movie_reader.dart',
      'rootBundle',
    ];
    for (final directory in sourceAgnostic) {
      for (final file in _dartFilesUnder(directory)) {
        final source = file.readAsStringSync();
        for (final detail in sourceDetails) {
          expect(source, isNot(contains(detail)), reason: file.path);
        }
      }
    }
    final rootBundleUsers = _dartFilesUnder('lib')
        .where((file) => file.readAsStringSync().contains('rootBundle'))
        .map((file) => file.path);
    expect(rootBundleUsers, ['lib/main.dart']);
  });

  test('the domain layer imports no Flutter and no other layer', () {
    for (final file in _dartFilesUnder('lib/domain')) {
      final source = file.readAsStringSync();
      expect(source, isNot(contains('package:flutter')), reason: file.path);
      expect(
        source,
        isNot(contains('package:jump_scare_app/')),
        reason: file.path,
      );
      expect(source, isNot(contains("import '../")), reason: file.path);
    }
  });
}
