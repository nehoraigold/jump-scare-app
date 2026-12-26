import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _name = 'ScaredyCat';

String _read(String path) => File(path).readAsStringSync();

Map<String, Object?> _manifest() =>
    jsonDecode(_read('web/manifest.json')) as Map<String, Object?>;

String _firstLine(String path) => _read(path).split('\n').first;

void main() {
  test('AC-4: the web title and iOS web title are ScaredyCat', () {
    final html = _read('web/index.html');

    expect(html, contains('<title>$_name</title>'));
    expect(
      html,
      contains('<meta name="apple-mobile-web-app-title" content="$_name">'),
    );
  });

  test('AC-4: the web manifest names the app ScaredyCat', () {
    final manifest = _manifest();

    expect(manifest['name'], _name);
    expect(manifest['short_name'], _name);
    expect(manifest['description'], isNot('A new Flutter project.'));
  });

  test('AC-5: README and CLAUDE.md headings say ScaredyCat', () {
    expect(_firstLine('README.md'), '# $_name');
    expect(_firstLine('CLAUDE.md'), '# $_name');
  });

  test('AC-5: the architecture diagram labels the app ScaredyCat', () {
    expect(_read('docs/ARCHITECTURE.md'), contains('app[$_name<br/>'));
  });
}
