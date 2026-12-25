import 'package:flutter_test/flutter_test.dart';

import 'todo_format.dart';

const _todo = TodoFormat.marker;

List<String> _problems(String source) =>
    const TodoFormat().problemsIn('lib/x.dart', source);

void main() {
  test('AC-15: a marker that names an issue and says why passes', () {
    expect(_problems('// $_todo(#22): enforce lints'), isEmpty);
    expect(_problems('call(); // $_todo(#7): retry on failure'), isEmpty);
  });

  test('AC-15: a marker with no issue, an owner or no text fails', () {
    const badMarkers = [
      '// $_todo: fix',
      '// $_todo(bob): fix',
      '// $_todo(#12)',
      '// $_todo(#12):',
      '// $_todo(#0): fix',
    ];
    for (final marker in badMarkers) {
      expect(_problems(marker), hasLength(1), reason: marker);
    }
  });

  test('AC-15: each problem names the file and the line', () {
    final problems = _problems('void f() {}\n// $_todo: fix\n');

    expect(problems, ['lib/x.dart:2: // $_todo: fix']);
  });

  test('E-6: a marker inside a string literal is flagged too', () {
    expect(_problems("final note = '$_todo: later';"), hasLength(1));
  });

  test('words that only contain the marker are not flagged', () {
    expect(_problems('void todo() {}\n// TODOs are tracked'), isEmpty);
  });
}
