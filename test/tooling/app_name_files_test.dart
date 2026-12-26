import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _name = 'ScaredyCat';

String _read(String path) => File(path).readAsStringSync();

String? _match(String source, String pattern) =>
    RegExp(pattern).firstMatch(source)?.group(1);

void main() {
  test('#127 AC-4: the web title and manifest name the app ScaredyCat', () {
    final html = _read('web/index.html');
    final manifest =
        jsonDecode(_read('web/manifest.json')) as Map<String, Object?>;

    expect(_match(html, r'<title>([^<]*)</title>'), _name);
    expect(
      _match(html, r'name="apple-mobile-web-app-title" content="([^"]*)"'),
      _name,
    );
    expect(manifest['name'], _name);
    expect(manifest['short_name'], _name);
    expect(manifest['description'], isNot('A new Flutter project.'));
  });

  test('#127 AC-5: README, CLAUDE.md and the architecture diagram say '
      'ScaredyCat', () {
    expect(_read('README.md').split('\n').first, '# $_name');
    expect(_read('CLAUDE.md').split('\n').first, '# $_name');
    expect(_read('docs/ARCHITECTURE.md'), contains('app[$_name<br/>'));
  });
}
