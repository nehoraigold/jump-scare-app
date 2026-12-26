import 'package:flutter/foundation.dart';

/// The `catchError` handler for a haptic call: the failure is reported, not
/// rethrown, because a missed haptic must never interrupt playback.
void Function(Object, StackTrace) reportHapticFailure(String action) =>
    (error, stack) => FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'haptics',
        context: ErrorDescription('while $action'),
      ),
    );
