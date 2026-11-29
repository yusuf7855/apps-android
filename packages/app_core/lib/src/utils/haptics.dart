import 'dart:async';

import 'package:flutter/services.dart';

/// Central haptics so the user-facing "Haptic feedback" switch is honored
/// everywhere. [enabled] is kept in sync by the settings controller.
abstract final class Haptics {
  static bool enabled = true;

  static void selection() {
    if (enabled) HapticFeedback.selectionClick();
  }

  static void light() {
    if (enabled) HapticFeedback.lightImpact();
  }

  static void medium() {
    if (enabled) HapticFeedback.mediumImpact();
  }

  static void heavy() {
    if (enabled) HapticFeedback.heavyImpact();
  }

  /// A two-step "success" pattern for celebrations.
  static void success() {
    if (!enabled) return;
    unawaited(HapticFeedback.mediumImpact());
    unawaited(
      Future<void>.delayed(
        const Duration(milliseconds: 90),
        HapticFeedback.lightImpact,
      ),
    );
  }
}
