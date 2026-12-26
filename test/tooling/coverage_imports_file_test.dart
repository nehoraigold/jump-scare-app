import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_imports_file.dart';

const _file = CoverageImportsFile();

String _formatted(String source) {
  final temp = Directory.systemTemp.createTempSync('coverage_imports_format');
  addTearDown(() => temp.deleteSync(recursive: true));
  final file = File('${temp.path}/generated_test.dart')
    ..writeAsStringSync(source);
  final result = Process.runSync('dart', ['format', file.path]);
  expect(result.exitCode, 0, reason: '${result.stderr}');
  return file.readAsStringSync();
}

void main() {
  test('AC-1: one sorted package import per path, then an empty main', () {
    expect(
      _file.render({'ui/b.dart', 'a.dart', 'domain/c.dart'}),
      "import 'package:jump_scare_app/a.dart';\n"
      "import 'package:jump_scare_app/domain/c.dart';\n"
      "import 'package:jump_scare_app/ui/b.dart';\n"
      '\n'
      'void main() {}\n',
    );
  });

  test('AC-2: dart format leaves the rendered source unchanged', () {
    final rendered = _file.render({
      'ui/screens/movie_screen/movie_timer_layout.dart',
      'main.dart',
    });

    expect(_formatted(rendered), rendered);
    expect(_formatted(_file.render({})), _file.render({}));
  });

  test('AC-3: rendering and reading back gives the same set', () {
    const paths = {
      'main.dart',
      'ui/screens/movie_screen/movie_timer_layout.dart',
      'data/http_movie_reader_2.dart',
      'a_b/c_d_e.dart',
    };

    expect(_file.importedPaths(_file.render(paths)), paths);
  });

  test('AC-4: an empty set renders only main and reads back empty', () {
    expect(_file.render({}), 'void main() {}\n');
    expect(_file.importedPaths(_file.render({})), isEmpty);
  });

  test('AC-5: only imports of this package are read back', () {
    const source = '''
// import 'package:jump_scare_app/commented.dart';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:jump_scare_app/kept.dart';
import 'package:jump_scare_app_other/other.dart';
import '../relative.dart';

/// import 'package:jump_scare_app/doc.dart';
void main() {}
''';

    expect(_file.importedPaths(source), {'kept.dart'});
  });
}
