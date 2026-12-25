import 'package:jump_scare_app/domain/jump_scare.dart';

/// A movie's jump scares in time order.
final class JumpScareSchedule {
  /// The backend promises no order, so the schedule sorts its own copy.
  JumpScareSchedule(Iterable<JumpScare> jumpScares)
    : _jumpScares = List.unmodifiable(
        jumpScares.toList()..sort((a, b) => a.time.compareTo(b.time)),
      );

  static final empty = JumpScareSchedule(const []);

  final List<JumpScare> _jumpScares;

  /// Every jump scare, in time order. The list can't be modified.
  List<JumpScare> get inTimeOrder => _jumpScares;

  /// Jump scares with `after < time <= upTo`, in time order.
  List<JumpScare> dueBetween({
    required Duration after,
    required Duration upTo,
  }) => _jumpScares
      .where((scare) => scare.time > after && scare.time <= upTo)
      .toList(growable: false);

  /// The first jump scare with `time > elapsed`, or null.
  JumpScare? nextAfter(Duration elapsed) {
    for (final scare in _jumpScares) {
      if (scare.time > elapsed) return scare;
    }
    return null;
  }

  /// How far [elapsed] is from 0 to the last jump scare, clamped to 0..1.
  /// 1.0 when the schedule is empty or the last scare is at zero.
  double progressAt(Duration elapsed) {
    if (_jumpScares.isEmpty) return 1;
    final end = _jumpScares.last.time.inMicroseconds;
    if (end <= 0) return 1;
    return (elapsed.inMicroseconds / end).clamp(0, 1).toDouble();
  }
}
