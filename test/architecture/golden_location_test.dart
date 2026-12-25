import 'package:flutter_test/flutter_test.dart';

import 'golden_location.dart';
import 'temp_project.dart';

const _golden = "expectLater(x, ${GoldenLocation.matcher}('a.png'));";

void main() {
  late TempProject project;

  setUp(() => project = TempProject());
  tearDown(() => project.delete());

  List<String> problems() =>
      const GoldenLocation().problemsIn(project.root.path);

  test('AC-5: a golden test outside test/ui/golden/ fails, naming it', () {
    project.write('test/ui/golden/inside_test.dart', _golden);
    project.write('test/ui/outside_test.dart', _golden);

    expect(problems(), ['test/ui/outside_test.dart']);
  });

  test('AC-5: golden tests only inside test/ui/golden/ pass', () {
    project.write('test/ui/golden/inside_test.dart', _golden);
    project.write('test/ui/golden/nested/deeper_test.dart', _golden);
    project.write('test/ui/plain_test.dart', 'void main() {}');

    expect(problems(), isEmpty);
  });

  test('AC-5: files that are not tests are not checked', () {
    project.write('test/ui/helper.dart', _golden);

    expect(problems(), isEmpty);
  });

  test('AC-5: every golden test in this repo is in test/ui/golden/', () {
    final problems = const GoldenLocation().problemsIn('.');

    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
