import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

// "Reduce motion" switch (Settings). Stored only on this device with
// shared_preferences, never in Firebase: it is a display preference, not data.
const _key = 'reduceMotion';

/// Current value; widgets that must react at once listen to it.
final reduceMotion = ValueNotifier<bool>(false);

/// Called once in main() before the app starts.
Future<void> loadReduceMotion() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    reduceMotion.value = prefs.getBool(_key) ?? false;
  } catch (e) {
    debugPrint('reduce motion not read: $e'); // default: motion on
  }
}

Future<void> setReduceMotion(bool on) async {
  reduceMotion.value = on; // applies now, even if saving fails
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, on);
  } catch (e) {
    debugPrint('reduce motion not saved: $e');
  }
}

/// Pure rule (unit tested): animate only if neither the phone's own
/// "remove animations" setting nor the app's switch turned motion off.
bool motionAllowed({required bool systemDisabled, required bool userReduced}) =>
    !systemDisabled && !userReduced;

/// For widgets: true when custom animations may run.
bool animationsOn(BuildContext context) => motionAllowed(
  systemDisabled: MediaQuery.disableAnimationsOf(context),
  userReduced: reduceMotion.value,
);
