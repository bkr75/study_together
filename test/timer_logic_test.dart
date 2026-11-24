import 'package:flutter_test/flutter_test.dart';
import 'package:study_together/services/timer_logic.dart';

// Uses the 25/5 x 4 preset unless stated otherwise.
Duration m(int minutes) => Duration(minutes: minutes);
Phase phase(Duration e, [int f = 25, int b = 5, int c = 4]) =>
    currentPhase(e, f, b, c);
Duration left(Duration e, [int f = 25, int b = 5, int c = 4]) =>
    remainingInPhase(e, f, b, c);
int cycle(Duration e, [int f = 25, int b = 5, int c = 4]) =>
    currentCycle(e, f, b, c);

void main() {
  test('T1: start of session', () {
    expect(phase(Duration.zero), Phase.focus);
    expect(left(Duration.zero), m(25));
    expect(cycle(Duration.zero), 1);
  });

  test('T2: middle of focus', () {
    expect(phase(m(10)), Phase.focus);
    expect(left(m(10)), m(15));
  });

  test('T3: exact boundary focus -> break', () {
    expect(phase(m(25)), Phase.rest);
    expect(left(m(25)), m(5));
    expect(phase(m(25) - const Duration(milliseconds: 1)), Phase.focus);
  });

  test('T4: middle of break', () {
    expect(phase(m(27)), Phase.rest);
    expect(left(m(27)), m(3));
    expect(cycle(m(27)), 1);
  });

  test('T5: exact boundary break -> next focus', () {
    expect(phase(m(30)), Phase.focus);
    expect(left(m(30)), m(25));
    expect(cycle(m(30)), 2);
  });

  test('T6: last cycle focus and break', () {
    expect(phase(m(100)), Phase.focus); // 3*30 + 10
    expect(cycle(m(100)), 4);
    expect(left(m(100)), m(15));
    expect(phase(m(117)), Phase.rest); // 3*30 + 27
    expect(left(m(117)), m(3));
  });

  test('T7: exactly finished', () {
    expect(phase(m(120)), Phase.finished);
    expect(left(m(120)), Duration.zero);
    expect(cycle(m(120)), 4);
  });

  test('T8: long after finished', () {
    expect(phase(m(500)), Phase.finished);
    expect(left(m(500)), Duration.zero);
    expect(cycle(m(500)), 4);
  });

  test('T9: negative elapsed is treated as zero', () {
    expect(phase(m(-5)), Phase.focus);
    expect(left(m(-5)), m(25));
    expect(cycle(m(-5)), 1);
  });

  test('T10: cycles = 1', () {
    expect(phase(Duration.zero, 25, 5, 1), Phase.focus);
    expect(phase(m(25), 25, 5, 1), Phase.rest);
    expect(phase(m(30), 25, 5, 1), Phase.finished);
    expect(cycle(m(40), 25, 5, 1), 1);
  });
}
