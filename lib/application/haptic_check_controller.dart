import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:jump_scare_app/application/haptic_check_status.dart';
import 'package:jump_scare_app/domain/haptic_device.dart';

/// Runs one visit's vibration check: a test buzz, then what the user felt.
class HapticCheckController extends ChangeNotifier {
  HapticCheckController(this._device, {this._cooldown = testCooldown})
    : _status = _device.isUnavailable
          ? HapticCheckStatus.unavailable
          : HapticCheckStatus.notTested;

  /// Long enough to stop an accidental double tap from buzzing twice.
  static const testCooldown = Duration(seconds: 1);

  final HapticDevice _device;
  final Duration _cooldown;
  HapticCheckStatus _status;
  Timer? _cooldownTimer;

  HapticCheckStatus get status => _status;

  bool get canTest => _cooldownTimer == null;

  void testVibration() {
    if (!canTest) return;
    _device.vibrate();
    if (_status != HapticCheckStatus.unavailable) {
      _status = HapticCheckStatus.sent;
    }
    _cooldownTimer = Timer(_cooldown, _endCooldown);
    notifyListeners();
  }

  void confirmFelt() => _answer(HapticCheckStatus.felt);

  void reportNotFelt() => _answer(HapticCheckStatus.notFelt);

  void _answer(HapticCheckStatus answer) {
    if (_status != HapticCheckStatus.sent) return;
    _status = answer;
    notifyListeners();
  }

  void _endCooldown() {
    _cooldownTimer = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }
}
