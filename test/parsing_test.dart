import 'package:aoc/parsing.dart';
import 'package:test/test.dart';

void main() {
  group('splitLines', () {
    test('ignores one trailing newline and accepts CRLF', () {
      expect(splitLines('a\r\nb\n'), ['a', 'b']);
    });

    test('keeps blank lines in the middle', () {
      expect(splitLines('a\n\nb'), ['a', '', 'b']);
    });
  });

  group('splitParagraphs', () {
    test('groups lines between blank lines', () {
      expect(splitParagraphs(['a', 'b', '', 'c']), [
        ['a', 'b'],
        ['c'],
      ]);
    });

    test('does not add an empty paragraph for a trailing blank line', () {
      expect(splitParagraphs(['a', '']), [
        ['a'],
      ]);
    });
  });

  group('splitWords', () {
    test('splits on any run of whitespace', () {
      expect(splitWords('  1 2\t 3\n\n4  '), ['1', '2', '3', '4']);
    });

    test('gives no words for blank text', () {
      expect(splitWords(' \n '), equals(<String>[]));
    });
  });

  group('extractInts', () {
    test('finds signed numbers among other text', () {
      expect(extractInts('p=0,4 v=3,-3'), [0, 4, 3, -3]);
    });

    test('treats dashes as separators when negatives is false', () {
      expect(extractInts('3-7 10-12', negatives: false), [3, 7, 10, 12]);
      expect(extractInts('3-7'), [3, -7]);
    });

    test('gives no numbers for text without digits', () {
      expect(extractInts('abc'), equals(<int>[]));
    });
  });

  group('splitCells', () {
    test('makes one cell per character with an empty separator', () {
      expect(splitCells(['12', '34'], '', int.parse), [
        [1, 2],
        [3, 4],
      ]);
    });

    test('splits on a separator', () {
      expect(splitCells(['a b', 'c d'], ' ', (s) => s), [
        ['a', 'b'],
        ['c', 'd'],
      ]);
    });
  });

  test('ParseUtil is exported', () {
    expect(ParseUtil.binaryToDecimal('1011'), 11);
  });
}
