import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/coverage/coverage_imports_file.dart';
import '../architecture/layer.dart';

const _package = 'scaredy_cat';

// Split so a repo-wide search for the old names finds nothing.
const _oldPackage =
    'jump_scare'
    '_app';
const _oldAppClass =
    'JumpScare'
    'App';

Iterable<File> _dartFiles(String root) =>
    Directory(root)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

String? _pubspecName() => RegExp(
  r'^name:\s*(\S+)',
  multiLine: true,
).firstMatch(File('pubspec.yaml').readAsStringSync())?.group(1);

void main() {
  test('#127 AC-6: the package is scaredy_cat everywhere it is named', () {
    expect(_pubspecName(), _package);
    expect(Layer.package, _package);
    expect(CoverageImportsFile.packageName, _package);
  });

  test('#127 AC-7: no Dart file imports the old package', () {
    final offenders = ['lib', 'test', 'tool']
        .expand(_dartFiles)
        .where(
          (file) => file.readAsStringSync().contains('package:$_oldPackage'),
        )
        .map((file) => file.path);

    expect(offenders, isEmpty);
  });

  test('#127 AC-7: ScaredyCatApp replaces the old app root', () {
    final root = File('lib/app/${_package}_app.dart');

    expect(File('lib/app/$_oldPackage.dart').existsSync(), isFalse);
    expect(root.readAsStringSync(), contains('class ScaredyCatApp '));
    final mentionsOldClass = _dartFiles('lib')
        .where((file) => file.readAsStringSync().contains(_oldAppClass));
    expect(mentionsOldClass, isEmpty);
  });

  test('#127 AC-16: jump scare stays as a domain term', () {
    expect(File('lib/domain/jump_scare.dart').existsSync(), isTrue);
    expect(File('lib/domain/jump_scare_alert.dart').existsSync(), isTrue);
  });
}
