import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/background_warning_plan.dart';

import '../fakes/scare_at.dart';

final _now = DateTime.utc(2026, 12, 26, 20);

List<Duration> _offsets(int count) => [
  for (var i = 1; i <= count; i++) seconds(i),
];

void main() {
  group('AC-13: BackgroundWarningPlan.times', () {
    test('iOS allows 64 pending notifications', () {
      expect(BackgroundWarningPlan.maxPending, 64);
    });

    test('nothing upcoming plans nothing', () {
      expect(BackgroundWarningPlan.times(const [], now: _now), isEmpty);
    });

    for (final count in [63, 64]) {
      test('$count scares are all planned, at now plus each', () {
        final times = BackgroundWarningPlan.times(_offsets(count), now: _now);

        expect(times, [for (final offset in _offsets(count)) _now.add(offset)]);
      });
    }

    for (final count in [65, 200]) {
      test('$count scares plan exactly the 64 soonest', () {
        final times = BackgroundWarningPlan.times(_offsets(count), now: _now);

        expect(times, [for (final offset in _offsets(64)) _now.add(offset)]);
      });
    }
  });

  test('AC-33: zero or negative offsets are dropped', () {
    final times = BackgroundWarningPlan.times([
      seconds(-1),
      Duration.zero,
      seconds(5),
    ], now: _now);

    expect(times, [_now.add(seconds(5))]);
  });
}
