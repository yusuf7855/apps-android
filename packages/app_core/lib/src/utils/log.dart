import 'package:flutter/foundation.dart';

/// Tiny logger: verbose in debug, silent in release (release builds must not
/// spam the device log, and logs may end up in bug reports).
abstract final class Log {
  static void d(String tag, Object? message) {
    if (kDebugMode) debugPrint('[$tag] $message');
  }

  static void e(String tag, Object error, [StackTrace? stack]) {
    if (kDebugMode) {
      debugPrint('[$tag] ERROR: $error');
      if (stack != null) debugPrint(stack.toString());
    }
  }
}
