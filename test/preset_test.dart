import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/models/preset.dart';

void main() {
  test('C1: valid custom settings -> null', () {
    expect(validateCustomPreset(40, 8, 3), isNull);
  });

  test('C2: lower and upper boundaries are valid', () {
    expect(validateCustomPreset(5, 1, 1), isNull);
    expect(validateCustomPreset(120, 30, 8), isNull);
  });

  test('C3: below the minimum is rejected', () {
    expect(validateCustomPreset(0, 5, 3), isNotNull);
    expect(validateCustomPreset(25, 0, 3), isNotNull);
    expect(validateCustomPreset(25, 5, 0), isNotNull);
  });

  test('C4: above the maximum is rejected', () {
    expect(validateCustomPreset(125, 5, 3), isNotNull);
    expect(validateCustomPreset(25, 31, 3), isNotNull);
    expect(validateCustomPreset(25, 5, 9), isNotNull);
  });

  test('C5: focus that is not a multiple of 5 is rejected', () {
    expect(validateCustomPreset(22, 5, 3), isNotNull);
    expect(validateCustomPreset(6, 5, 3), isNotNull);
  });

  test('C6: custom id has the expected format', () {
    expect(Preset.custom(40, 8, 3).id, 'c40-8-3');
  });

  test('C7: custom id contains no characters Firebase forbids in keys', () {
    for (final f in customFocusChoices) {
      for (final b in [1, 30]) {
        for (final c in [1, 8]) {
          expect(Preset.custom(f, b, c).id, isNot(matches(r'[.$#\[\]/]')));
        }
      }
    }
  });

  test('C8: different settings give different ids, same settings the same', () {
    expect(Preset.custom(40, 8, 3).id, isNot(Preset.custom(40, 8, 4).id));
    expect(Preset.custom(40, 8, 3).id, Preset.custom(40, 8, 3).id);
  });

  test('C9: custom equal to a built-in preset uses the built-in id', () {
    expect(Preset.custom(25, 5, 4).id, '25-5');
    expect(presetIdFor(25, 5, 4), '25-5');
    expect(presetIdFor(25, 5, 2), 'c25-5-2'); // same minutes, other cycles
  });
}
