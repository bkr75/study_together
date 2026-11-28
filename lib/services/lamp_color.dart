import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

// "Your lamp colour" (Settings, DESIGN.md 19). Stored only on this device
// with shared_preferences, like Reduce motion: a display preference, not
// data. The partner still sees the usual seaglass for "their partner".
const _key = 'lampHue';

/// Pure: the stored name back to a hue; anything unknown is amber.
LampHue hueFromName(String? name) => LampHue.values.firstWhere(
      (h) => h.name == name,
      orElse: () => LampHue.amber,
    );

/// Called once in main() before the app starts (no flash of amber).
Future<void> loadLampHue() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    lampHue.value = hueFromName(prefs.getString(_key));
  } catch (e) {
    debugPrint('lamp colour not read: $e'); // default: amber
  }
}

Future<void> setLampHue(LampHue hue) async {
  lampHue.value = hue; // applies now, even if saving fails
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, hue.name);
  } catch (e) {
    debugPrint('lamp colour not saved: $e');
  }
}
