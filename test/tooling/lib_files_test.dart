import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/lib_files.dart';
import '../architecture/temp_project.dart';

void main() {
  late TempProject project;

  setUp(() => project = TempProject());
  tearDown(() => project.delete());

  test('AC-6: only .dart files, relative to lib/, with / separators', () {
    project
      ..write('lib/main.dart', '')
      ..write('lib/ui/screens/movie_screen/layout.dart', '')
      ..write('lib/assets/notes.txt', '')
      ..write('test/outside_test.dart', '');
    Directory('${project.libRoot}/empty').createSync();

    expect(libFiles(Directory(project.libRoot)), {
      'main.dart',
      'ui/screens/movie_screen/layout.dart',
    });
  });

  test(r'AC-6: Windows \ separators become /', () {
    expect(
      libRelativePath(r'C:\app\lib\ui\a.dart', libRoot: r'C:\app\lib'),
      'ui/a.dart',
    );
    expect(libRelativePath('lib/ui/a.dart', libRoot: 'lib/'), 'ui/a.dart');
  });

  test('AC-6: a path outside lib/ is rejected', () {
    expect(
      () => libRelativePath('test/a.dart', libRoot: 'lib'),
      throwsArgumentError,
    );
  });

  test('AC-7: a missing or empty lib/ has no files', () {
    expect(libFiles(Directory(project.libRoot)), isEmpty);

    Directory(project.libRoot).createSync();

    expect(libFiles(Directory(project.libRoot)), isEmpty);
  });
}
