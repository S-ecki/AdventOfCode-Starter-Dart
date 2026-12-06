import 'dart:io';

import 'package:aoc/aoc.dart';
import 'package:test/test.dart';

void main() {
  group('InputUtil', () {
    test('does not read the input file until it is used', () {
      // Day 99 has no input file.
      final input = InputUtil(99);
      expect(() => input.asString, throwsA(isA<PathNotFoundException>()));
      expect(input.getPerLine, throwsA(isA<PathNotFoundException>()));
    });

    test('splits on any run of whitespace', () {
      final input = InputUtil.fromMultiLineString('  1 2\t 3\n\n4   5  \n');
      expect(input.getPerWhitespace(), ['1', '2', '3', '4', '5']);
    });

    test('returns no words for blank input', () {
      final blank = InputUtil.fromMultiLineString(' \n ');
      expect(blank.getPerWhitespace(), equals(<String>[]));
    });

    test('reads example lines the same way as the input file', () {
      final input = InputUtil.fromMultiLineString('a\r\n\nb\n');
      expect(input.getPerLine(), ['a', '', 'b']);
      expect(input.getParagraphLines(), [
        ['a'],
        ['b'],
      ]);
    });

    test('extracts every number', () {
      final input = InputUtil.fromMultiLineString('x=12, y=-3\n5');
      expect(input.getInts(), [12, -3, 5]);
    });
  });
}
