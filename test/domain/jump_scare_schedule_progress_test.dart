import 'package:flutter_test/flutter_test.dart';
import 'package:jump_scare_app/domain/jump_scare_schedule.dart';

import '../fakes/scare_at.dart';

JumpScareSchedule _scheduleAt(List<Duration> times) =>
    JumpScareSchedule(times.map(scareAt));

void main() {
  test('AC-19: progress runs from 0 to the last scare, then stays full', () {
    final schedule = _scheduleAt([seconds(120), seconds(60)]);

    expect(schedule.progressAt(Duration.zero), 0.0);
    expect(schedule.progressAt(seconds(60)), 0.5);
    expect(schedule.progressAt(seconds(120)), 1.0);
    expect(schedule.progressAt(seconds(180)), 1.0);
  });

  test('AC-20: an empty schedule, or a last scare at zero, is full', () {
    expect(JumpScareSchedule.empty.progressAt(Duration.zero), 1.0);
    expect(_scheduleAt([Duration.zero]).progressAt(Duration.zero), 1.0);
    expect(_scheduleAt([Duration.zero]).progressAt(seconds(5)), 1.0);
  });

  test('AC-21: a negative elapsed time gives 0', () {
    final schedule = _scheduleAt([seconds(60)]);

    expect(schedule.progressAt(const Duration(microseconds: -1)), 0.0);
    expect(schedule.progressAt(seconds(-30)), 0.0);
  });
}
