import 'package:flutter/foundation.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Keeps the screen on while a session or a study hall runs.
///
/// Why: leaving the app counts as "away" during focus (DESIGN.md 17), and a
/// phone that locks by itself leaves the app too. Without this, a student who
/// only studies (no touching the phone) would flicker for the partner after the
/// screen timeout and lose the twin star. The timer is not affected: it comes
/// from the server clock.
///
/// A failure here must never break the session (for example on a platform
/// without the plugin), so errors are only logged. The call also gives up
/// after 2 seconds, as a safety net against a plugin that never answers.
Future<void> keepScreenOn(bool on) async {
  try {
    await (on ? WakelockPlus.enable() : WakelockPlus.disable()).timeout(
      const Duration(seconds: 2),
    );
  } catch (e) {
    debugPrint('keepScreenOn($on) failed: $e');
  }
}
