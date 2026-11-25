import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../models/preset.dart';
import '../theme/app_theme.dart';
import 'ui.dart';

/// Figma frame 09 "Custom duration" sheet: three steppers.
/// Asks for focus / break / cycles. Returns null if cancelled.
Future<Preset?> showCustomPresetDialog(BuildContext context) {
  var focus = 25, rest = 5, cycles = 4;
  return showModalBottomSheet<Preset>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.paper,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) {
        // Steps through the same allowed values the validation uses.
        Widget stepper(String title, String range, int value, List<int> items,
            void Function(int) onPick) {
          final i = items.indexOf(value);
          Widget round(IconData icon, String label, int? to) => IconButton(
                tooltip: label,
                style: IconButton.styleFrom(
                    backgroundColor: AppColors.lampSoft,
                    foregroundColor: AppColors.ink,
                    disabledBackgroundColor: AppColors.paper),
                icon: PhosphorIcon(icon, size: 20),
                onPressed: to == null ? null : () => setState(() => onPick(to)),
              );
          return Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
            decoration: cardDecoration(),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.body),
                      Text(range,
                          style: AppText.caption.copyWith(color: AppColors.mutedOnLight)),
                    ]),
              ),
              round(PhosphorIconsDuotone.minus, 'Less $title',
                  i > 0 ? items[i - 1] : null),
              SizedBox(
                width: 44,
                child: Text('$value',
                    textAlign: TextAlign.center, style: AppText.h2),
              ),
              round(PhosphorIconsDuotone.plus, 'More $title',
                  i < items.length - 1 ? items[i + 1] : null),
            ]),
          );
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Custom session', style: AppText.h1),
              const SizedBox(height: 16),
              stepper('Focus minutes', '5 to 120, step 5', focus,
                  customFocusChoices, (v) => focus = v),
              const SizedBox(height: 10),
              stepper('Break minutes', '1 to 30', rest, customBreakChoices,
                  (v) => rest = v),
              const SizedBox(height: 10),
              stepper('Cycles', '1 to 8', cycles, customCycleChoices,
                  (v) => cycles = v),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: AppColors.lampSoft,
                    borderRadius: BorderRadius.circular(16)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const PhosphorIcon(PhosphorIconsDuotone.lightbulb, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                        "You're matched only with someone who picks the same "
                        'settings, so presets match faster.',
                        style: AppText.bodySmall),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              FilledButton(
                // The steppers only offer valid values, but keep the check
                // so the rule stays in one tested place.
                onPressed: validateCustomPreset(focus, rest, cycles) == null
                    ? () => Navigator.pop(sheet, Preset.custom(focus, rest, cycles))
                    : null,
                child: const Text('Use these settings'),
              ),
              TextButton(
                  onPressed: () => Navigator.pop(sheet),
                  child: const Text('Cancel')),
            ],
          ),
        );
      },
    ),
  );
}
