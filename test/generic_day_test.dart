import 'dart:async';

import 'package:aoc/aoc.dart';
import 'package:test/test.dart';

/// A day whose part 2 answer is text, like 2024 day 23.
class _TextAnswerDay extends GenericDay {
  // Day 99 has no input file; tests always supply an example.
  _TextAnswerDay() : super(99);

  @override
  List<String> parseInput() => input.getPerWhitespace();

  @override
  int solvePart1() => parseInput().length;

  @override
  String solvePart2() => (parseInput()..sort()).join(',');
}

void main() {
  group('GenericDay', () {
    test('can be created and tested without an input file', () {
      final day = _TextAnswerDay()..inputForTesting = 'ta de co ka';
      expect(day.solvePart1(), 4);
    });

    test('allows text answers', () {
      final day = _TextAnswerDay()..inputForTesting = 'ta de co ka';
      expect(day.solvePart2(), 'co,de,ka,ta');
    });

    test('prints text answers', () {
      final printed = <String>[];
      final day = _TextAnswerDay()..inputForTesting = 'ta de co ka';
      runZonedWithPrint(day.printSolutions, printed.add);
      expect(
        printed.join('\n'),
        contains('Solution for part two: co,de,ka,ta'),
      );
    });
  });
}

/// Runs [body], sending everything it prints to [onPrint].
void runZonedWithPrint(void Function() body, void Function(String) onPrint) {
  Zone.current
      .fork(
        specification: ZoneSpecification(
          print: (_, __, ___, line) => onPrint(line),
        ),
      )
      .run(body);
}
