import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'architecture_check.dart';
import 'layer.dart';
import 'source_file.dart';
import 'temp_project.dart';

String _lines(int count) => List.filled(count, '// line').join('\n');

void main() {
  late TempProject project;

  setUp(() => project = TempProject());
  tearDown(() => project.delete());

  test('AC-2: a file outside every layer folder fails, naming it', () {
    project.write('lib/widgets/x.dart', '');
    project.write('lib/loose.dart', '');

    final problems = project.problems();

    expect(problems, hasLength(2));
    expect(problems, contains(contains('widgets/x.dart')));
    expect(problems, contains(contains('loose.dart')));
  });

  test('AC-13: Windows-style paths still map to a layer', () {
    final file = SourceFile(
      File(r'C:\app\lib\ui\screens\a.dart'),
      libRoot: r'C:\app\lib',
    );

    expect(file.libPath, 'ui/screens/a.dart');
    expect(file.layer, Layer.ui);
    expect(SourceFile(File(r'lib\main.dart')).layer, Layer.compositionRoot);
  });

  test('AC-15: 150 lines pass and 151 fail, naming the file and count', () {
    project.write('lib/domain/ok.dart', _lines(ArchitectureCheck.maxLines));
    project.write('lib/domain/long.dart', _lines(151));

    final problems = project.problems();

    expect(problems, hasLength(1));
    expect(problems.single, contains('domain/long.dart'));
    expect(problems.single, contains('151'));
  });

  test('AC-17: files under test/ are not checked against the limit', () {
    project.write('test/long_test.dart', _lines(400));
    project.write('lib/domain/ok.dart', '');

    expect(project.problems(), isEmpty);
  });

  test('AC-30: empty folders and non-Dart files are ignored', () {
    Directory('${project.libRoot}/empty').createSync(recursive: true);
    project.write('lib/notes.txt', _lines(400));
    project.write('lib/domain/ok.dart', '');

    expect(project.problems(), isEmpty);
  });

  test('importedLayers and importedPackages resolve every directive', () {
    final file = project.importing('ui/a.dart', [
      'dart:async',
      'package:provider/provider.dart',
      '../domain/x.dart',
      'package:jump_scare_app/application/y.dart',
    ]);

    expect(file.importedLayers, [Layer.domain, Layer.application]);
    expect(file.importedPackages, ['package:provider/provider.dart']);
  });
}
