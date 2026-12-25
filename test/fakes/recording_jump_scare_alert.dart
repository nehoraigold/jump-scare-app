import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_alert.dart';

/// Remembers every jump scare it was asked to warn about.
class RecordingJumpScareAlert implements JumpScareAlert {
  final List<JumpScare> _warned = [];

  List<JumpScare> get warned => List.unmodifiable(_warned);

  @override
  void warn(JumpScare jumpScare) => _warned.add(jumpScare);
}
