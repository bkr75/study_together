import 'package:flutter/material.dart';
import '../models/preset.dart';

/// Asks for focus / break / cycles. Returns null if cancelled.
Future<Preset?> showCustomPresetDialog(BuildContext context) {
  var focus = 25, rest = 5, cycles = 4;
  String? error;
  return showDialog<Preset>(
    context: context,
    builder: (_) => StatefulBuilder(
      builder: (context, setState) {
        Widget choice(String label, int value, List<int> items,
                void Function(int) onPick) =>
            Row(children: [
              Expanded(child: Text(label)),
              DropdownButton<int>(
                value: value,
                items: [
                  for (final i in items)
                    DropdownMenuItem(value: i, child: Text('$i'))
                ],
                onChanged: (v) => setState(() => onPick(v!)),
              ),
            ]);
        return AlertDialog(
          title: const Text('Custom session'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              choice('Focus (min)', focus, customFocusChoices, (v) => focus = v),
              choice('Break (min)', rest, customBreakChoices, (v) => rest = v),
              choice('Cycles', cycles, customCycleChoices, (v) => cycles = v),
              const SizedBox(height: 8),
              const Text(
                  'You are matched only with someone who picks exactly the '
                  'same settings, so the standard presets match faster.',
                  style: TextStyle(fontSize: 12)),
              if (error != null)
                Text(error!, style: const TextStyle(color: Colors.red)),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                final e = validateCustomPreset(focus, rest, cycles);
                if (e != null) {
                  setState(() => error = e);
                } else {
                  Navigator.pop(context, Preset.custom(focus, rest, cycles));
                }
              },
              child: const Text('Use'),
            ),
          ],
        );
      },
    ),
  );
}
