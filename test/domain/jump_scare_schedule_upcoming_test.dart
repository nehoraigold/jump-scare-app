import 'package:flutter_test/flutter_test.dart';
import 'package:scaredy_cat/domain/due_jump_scare.dart';
import 'package:scaredy_cat/domain/jump_scare_schedule.dart';

import '../fakes/scare_at.dart';

JumpScareSchedule _scheduleAt(List<int> times) =>
    JumpScareSchedule(times.map((time) => scareAt(seconds(time))));

void main() {
  group('AC-12: timesUntilUpcoming', () {
    test('an empty schedule has nothing upcoming', () {
      expect(
        JumpScareSchedule.empty.timesUntilUpcoming(Duration.zero),
        isEmpty,
      );
    });

    test('at 0:00:00 every scare after it is upcoming, soonest first', () {
      final schedule = _scheduleAt([300, 10, 60]);

      expect(schedule.timesUntilUpcoming(Duration.zero), [
        seconds(10),
        seconds(60),
        seconds(300),
      ]);
    });

    test('a scare exactly at elapsed is due, as DueJumpScare says', () {
      final schedule = _scheduleAt([10, 60]);

      expect(schedule.timesUntilUpcoming(seconds(10)), [seconds(50)]);
      expect(
        DueJumpScare.find(schedule, after: seconds(9), upTo: seconds(10)),
        isNotNull,
      );
    });

    test('after the last scare nothing is upcoming', () {
      expect(_scheduleAt([10, 60]).timesUntilUpcoming(seconds(61)), isEmpty);
    });

    test('scares at the same time are both kept', () {
      expect(_scheduleAt([30, 30]).timesUntilUpcoming(seconds(20)), [
        seconds(10),
        seconds(10),
      ]);
    });
  });
}
