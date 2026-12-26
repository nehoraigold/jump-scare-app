import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_imports.dart';
import '../architecture/temp_project.dart';

const _generatedPath = 'test/generated/coverage_imports_test.dart';

void main() {
  late TempProject project;

  setUp(() {
    project = TempProject()
      ..write('lib/a.dart', '')
      ..write('lib/ui/b.dart', '')
      ..write('lib/c.g.dart', '');
  });
  tearDown(() => project.delete());

  Directory lib() => Directory(project.libRoot);
  File generated() => File('${project.root.path}/$_generatedPath');

  void generate({List<String> excluded = const ['c.g.dart']}) =>
      writeCoverageImports(lib: lib(), target: generated(), excluded: excluded);

  List<String> problems({List<String> excluded = const ['c.g.dart']}) =>
      coverageImportProblems(
        lib: lib(),
        generated: generated(),
        excluded: excluded,
      );

  test('AC-8: imports of lib/ minus the exclusions have no problems', () {
    generate();

    expect(problems(), isEmpty);
  });

  test('AC-9: a missing generated file is a problem', () {
    expect(problems(), ['No coverage imports at ${generated().path}']);
  });

  test('AC-10: a lib/ file added after generating is named', () {
    generate();
    project.write('lib/ui/new.dart', '');

    expect(problems(), [
      "the coverage imports lack 'ui/new.dart': "
          'regenerate the coverage imports',
    ]);
  });

  test('AC-11: an import of a deleted or excluded file is reported', () {
    generate(excluded: []);
    File('${project.libRoot}/a.dart').deleteSync();

    expect(problems(), [
      "the coverage imports load unmeasured 'a.dart': "
          'regenerate the coverage imports',
      "the coverage imports load unmeasured 'c.g.dart': "
          'regenerate the coverage imports',
    ]);
  });

  test('AC-11: a stale exclusion is still reported', () {
    generate();

    expect(problems(excluded: ['c.g.dart', 'old.g.dart']), [
      "remove 'old.g.dart' from excludedFromCoverage: no such file in lib/",
    ]);
  });

  test('AC-14: the generator creates the folder and the measured imports', () {
    generate();

    expect(generated().readAsStringSync(), '''
import 'package:jump_scare_app/a.dart';
import 'package:jump_scare_app/ui/b.dart';

void main() {}
''');
  });

  test('AC-15: regenerating after lib/ changes leaves no stale imports', () {
    generate();
    File('${project.libRoot}/a.dart').deleteSync();
    project.write('lib/d.dart', '');

    generate();

    expect(generated().readAsStringSync(), isNot(contains('/a.dart')));
    expect(generated().readAsStringSync(), contains('/d.dart'));
    expect(problems(), isEmpty);
  });
}
