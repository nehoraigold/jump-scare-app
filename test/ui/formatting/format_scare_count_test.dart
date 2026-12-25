import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/ui/formatting/format_scare_count.dart';

void main() {
  test('AC-7: the count is singular only for one scare', () {
    expect(formatScareCount(0), '0 jump scares');
    expect(formatScareCount(1), '1 jump scare');
    expect(formatScareCount(2), '2 jump scares');
    expect(formatScareCount(12), '12 jump scares');
  });
}
