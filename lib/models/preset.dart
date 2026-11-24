import 'package:flutter/foundation.dart' show kDebugMode;

/// A study duration option. The id is also the queue key, so two users are
/// matched only when their ids (= all three settings) are identical.
class Preset {
  final String id;
  final int focusMin;
  final int breakMin;
  final int cycles;

  /// Built-in presets: id is "focus-break" (e.g. "25-5").
  const Preset(this.focusMin, this.breakMin, this.cycles)
      : id = '$focusMin-$breakMin';

  const Preset._(this.id, this.focusMin, this.breakMin, this.cycles);

  /// Custom preset, e.g. "c40-8-3". Only digits, letters and "-", so it is a
  /// valid Firebase key (no . $ # [ ] /). The "c" prefix keeps it apart from
  /// the built-in ids. If the values equal a built-in preset, that one is used
  /// so both users still end up in the same queue.
  factory Preset.custom(int focusMin, int breakMin, int cycles) {
    for (final p in presets) {
      if (p.focusMin == focusMin &&
          p.breakMin == breakMin &&
          p.cycles == cycles) {
        return p;
      }
    }
    return Preset._('c$focusMin-$breakMin-$cycles', focusMin, breakMin, cycles);
  }

  String get label => '$focusMin min focus / $breakMin min break x $cycles';
}

const presets = [
  Preset(25, 5, 4),
  Preset(50, 10, 2),
  Preset(15, 3, 4), // short one for quick testing
  if (kDebugMode) Preset(1, 1, 2), // 4-minute session, debug builds only
];

/// The id shown in history rows: same rule as when the preset was chosen.
String presetIdFor(int focusMin, int breakMin, int cycles) =>
    Preset.custom(focusMin, breakMin, cycles).id;

/// Choices offered by the custom dialog (same limits as the validation).
final customFocusChoices = [for (var m = 5; m <= 120; m += 5) m];
final customBreakChoices = [for (var m = 1; m <= 30; m++) m];
final customCycleChoices = [for (var c = 1; c <= 8; c++) c];

/// Returns an error message, or null when the custom settings are valid.
String? validateCustomPreset(int focus, int rest, int cycles) {
  if (focus < 5 || focus > 120) return 'Focus must be 5 to 120 minutes.';
  if (focus % 5 != 0) return 'Focus must be a multiple of 5 minutes.';
  if (rest < 1 || rest > 30) return 'Break must be 1 to 30 minutes.';
  if (cycles < 1 || cycles > 8) return 'Cycles must be 1 to 8.';
  return null;
}
