import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// "Save your progress" banner on Summary: guests only, once per install.
// The "already shown" flag lives on this device (shared_preferences, like
// Reduce motion), never in Firebase.
const _key = 'saveBannerShown';

/// Pure rule (unit tested): show it to a guest after a COMPLETED session,
/// and only if it was never shown on this install.
bool shouldShowSaveBanner(
        {required bool guest,
        required bool completed,
        required bool alreadyShown}) =>
    guest && completed && !alreadyShown;

/// True the first time it is called for a guest's completed session, and
/// records that, so the banner never comes back on this install.
Future<bool> takeSaveBanner(
    {required bool guest, required bool completed}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final show = shouldShowSaveBanner(
        guest: guest,
        completed: completed,
        alreadyShown: prefs.getBool(_key) ?? false);
    if (show) await prefs.setBool(_key, true);
    return show;
  } catch (e) {
    debugPrint('save banner flag not read: $e');
    return false; // cannot remember it: better not to show it every time
  }
}
