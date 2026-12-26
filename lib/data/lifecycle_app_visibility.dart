import 'package:flutter/widgets.dart';

import 'package:scaredy_cat/domain/app_visibility.dart';

/// Whether the app is on screen, from Flutter's app lifecycle.
///
/// Control Center and system prompts make the app inactive but leave it
/// visible, so only hidden and later states count as off screen.
class LifecycleAppVisibility implements AppVisibility {
  LifecycleAppVisibility({WidgetsBinding? binding})
    : _isVisible = _isShown(
        (binding ?? WidgetsBinding.instance).lifecycleState,
      ) {
    _listener = AppLifecycleListener(
      binding: binding,
      onShow: _show,
      onHide: _hide,
    );
  }

  late final AppLifecycleListener _listener;
  bool _isVisible;
  void Function() _onChanged = _ignore;

  @override
  bool get isVisible => _isVisible;

  @override
  set onChanged(void Function() listener) => _onChanged = listener;

  @override
  void dispose() {
    _onChanged = _ignore;
    _listener.dispose();
  }

  void _show() => _change(isVisible: true);

  void _hide() => _change(isVisible: false);

  void _change({required bool isVisible}) {
    _isVisible = isVisible;
    _onChanged();
  }

  // Null means the platform hasn't reported a state yet, as at launch.
  static bool _isShown(AppLifecycleState? state) => switch (state) {
    null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => false,
  };

  static void _ignore() {}
}
