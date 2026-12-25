import 'package:jump_scare_app/domain/haptic_device.dart';
import 'package:jump_scare_app/domain/jump_scare.dart';
import 'package:jump_scare_app/domain/jump_scare_alert.dart';

/// Vibrates the device at each jump scare.
class HapticJumpScareAlert implements JumpScareAlert {
  const HapticJumpScareAlert(this._device);

  final HapticDevice _device;

  @override
  void warn(JumpScare jumpScare) => _device.vibrate();
}
