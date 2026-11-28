import 'package:flutter/services.dart';

/// The ONE place where haptic strength is chosen. Screens name the moment
/// ("the lamp was switched on"), never an intensity, so the app cannot drift
/// into buzzing. One haptic per committed event, never per animation frame.
///
/// shortcut: no in-app on/off switch; the phone's own "touch feedback"
/// setting already silences these. Add a Settings toggle if UAT asks for it.
abstract final class AppHaptics {
  /// A duration pill or chip was picked.
  static void select() => HapticFeedback.selectionClick();

  /// The lamp's pull chain clicks (start looking for a partner, sign in).
  static void switchOn() => HapticFeedback.lightImpact();

  /// Focus <-> break, or the session finished.
  static void phaseChange() => HapticFeedback.mediumImpact();

  /// A partner sat down: their lamp lit up.
  static void partnerJoined() => HapticFeedback.mediumImpact();

  /// The check-in on Summary: the session's star is born.
  static void success() => HapticFeedback.mediumImpact();

  /// A thank-you was sent to the partner.
  static void sent() => HapticFeedback.lightImpact();
}
