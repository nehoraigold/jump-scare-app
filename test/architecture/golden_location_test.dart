import 'package:flutter_test/flutter_test.dart';

import 'golden_location.dart';
import 'temp_project.dart';

const _matcher = GoldenLocation.matcher;
const _declaration = GoldenLocation.declaration;
const _comparison = "expectLater(x, $_matcher('a.png'));";
const _golden = "$_declaration'a', goldenFile: 'a.png');";

void main() {
  late TempProject project;

  setUp(() => project = TempProject());
  tearDown(() => project.delete());

  List<String> problems() =>
      const GoldenLocation().problemsIn(project.root.path);

  test('AC-15: the matcher outside the helper fails, naming the file', () {
    project.write(GoldenLocation.helper, _comparison);
    project.write('test/ui/golden/inside_test.dart', _comparison);
    project.write('test/ui/golden/frame.dart', _comparison);
    project.write('test/ui/outside_test.dart', _comparison);

    expect(
      problems(),
      unorderedEquals([
        'test/ui/golden/inside_test.dart: $_matcher',
        'test/ui/golden/frame.dart: $_matcher',
        'test/ui/outside_test.dart: $_matcher',
      ]),
    );
  });

  test('AC-15: a golden declared outside test/ui/golden/ fails', () {
    project.write('test/ui/golden/inside_test.dart', _golden);
    project.write('test/ui/outside_test.dart', _golden);

    expect(problems(), ['test/ui/outside_test.dart: $_declaration']);
  });

  test(
    'AC-15: goldens declared in the folder, compared by the helper, pass',
    () {
      project.write(GoldenLocation.helper, _comparison);
      project.write('test/ui/golden/inside_test.dart', _golden);
      project.write('test/ui/golden/nested/deeper_test.dart', _golden);
      project.write('test/ui/plain_test.dart', 'void main() {}');

      expect(problems(), isEmpty);
    },
  );

  test('AC-15: a helper outside the folder that names testGolden passes', () {
    project.write('test/ui/helper.dart', _golden);

    expect(problems(), isEmpty);
  });

  test('AC-15: every golden in this repo follows the rule', () {
    final problems = const GoldenLocation().problemsIn('.');

    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
