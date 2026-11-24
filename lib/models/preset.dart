import 'package:flutter/foundation.dart' show kDebugMode;

/// A study duration option. The id (e.g. "25-5") is also the queue key.
class Preset {
  final String id;
  final int focusMin;
  final int breakMin;
  final int cycles;

  const Preset(this.focusMin, this.breakMin, this.cycles)
      : id = '$focusMin-$breakMin';

  String get label => '$focusMin min focus / $breakMin min break x $cycles';
}

const presets = [
  Preset(25, 5, 4),
  Preset(50, 10, 2),
  Preset(15, 3, 4), // short one for quick testing
  if (kDebugMode) Preset(1, 1, 2), // 4-minute session, debug builds only
];
