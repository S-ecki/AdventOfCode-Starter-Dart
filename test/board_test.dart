import 'package:aoc/aoc.dart';
import 'package:test/test.dart';

/// Board tests
/// Needs more tests
void main() {
  group('Coordinate Tests', () {
    // Test case for addition of positive numbers
    test('verify offsetTo', () {
      const coord = AbsoluteCoordinate(row: 2, col: 3);
      const targetCoord = AbsoluteCoordinate(row: 8, col: 8);

      expect(
        coord.offsetTo(targetCoord),
        equals(
          const OffsetCoordinate(row: 6, col: 5),
        ),
      );
    });
  });

  // Group your tests together
  group('Board Tests', () {
    // Test case for addition of positive numbers
    test('create a board and validate', () {
      final board = Board<String>(
        field: [
          ['00', '01', '02'],
          ['10', '11', '12'],
          ['20', '21', '22'],
        ],
      ); // Assuming Board is a class you want to test

      expect(board.boardWidth, equals(3));
      expect(board.boardHeight, equals(3));
      expect(board.getValueAt(row: 1, col: 1), equals('11'));
      expect(board.getRow(0), equals(['00', '01', '02']));
      expect(board.getColumn(0), equals(['00', '10', '20']));
      expect(
        board.adjacent(const AbsoluteCoordinate(row: 0, col: 0)),
        equals([
          const AbsoluteCoordinate(row: 0, col: 1),
          const AbsoluteCoordinate(row: 1, col: 0),
        ]),
      );
    });

    test('adjacentWhere', () {
      // the board has one that shouldn't be returned
      final board = Board<String>(
        field: [
          ['00', '01', '02'],
          ['XX', '11', 'XX'],
          ['XX', '21', '22'],
        ],
      );

      final found =
          board.adjacentWhere(const AbsoluteCoordinate(row: 1, col: 1), 'XX');
      expect(
        found.length,
        equals(2),
      );
      expect(found.contains(const AbsoluteCoordinate(row: 1, col: 0)), isTrue);
      expect(found.contains(const AbsoluteCoordinate(row: 1, col: 2)), isTrue);
    });

    test('neighborsWhere', () {
      // the board has one that shouldn't be returned
      final board = Board<String>(
        field: [
          ['00', '01', '02'],
          ['XX', '11', 'XX'],
          ['XX', '21', '22'],
        ],
      );

      final found =
          board.neighboursWhere(const AbsoluteCoordinate(row: 1, col: 1), 'XX');
      expect(
        found.length,
        equals(3),
      );
      expect(found.contains(const AbsoluteCoordinate(row: 1, col: 0)), isTrue);
      expect(found.contains(const AbsoluteCoordinate(row: 1, col: 2)), isTrue);
      expect(found.contains(const AbsoluteCoordinate(row: 2, col: 0)), isTrue);
    });

    test('find positionsOf', () {
      final board = Board<String>(
        field: [
          ['00', '01', '11'],
          ['10', '11', '12'],
          ['11', '21', '22'],
        ],
      ); // Assuming Board is a class you want to test

      expect(board.boardWidth, equals(3));
      expect(board.boardHeight, equals(3));
      final foundLocations = board.positionsOf('11');
      expect(
        foundLocations.length,
        equals(3),
      );
      expect(
        foundLocations.contains(const AbsoluteCoordinate(row: 0, col: 2)),
        isTrue,
      );
      expect(
        foundLocations.contains(const AbsoluteCoordinate(row: 1, col: 1)),
        isTrue,
      );
      expect(
        foundLocations.contains(const AbsoluteCoordinate(row: 2, col: 0)),
        isTrue,
      );
      expect(
        foundLocations.contains(const AbsoluteCoordinate(row: 2, col: 2)),
        isFalse,
      );
    });

    test('find positionsOfAll', () {
      final board = Board<String>(
        field: [
          ['.', 'A', '.'],
          ['.', 'A', 'O'],
          ['A', 'O', '.'],
        ],
      ); // Assuming Board is a class you want to test

      final allTypes = board.positionsOfAll(ignoreValue: '.');
      expect(allTypes.length, equals(2));
      expect(allTypes, contains('A'));
      expect(allTypes['A']!.length, equals(3));
      expect(allTypes, contains('O'));
      expect(allTypes['O']!.length, equals(2));
      expect(allTypes, isNot(contains('.')));
    });
  });

  group('Coordinate Tests', () {
    test('AbsoluteCoordinate', () {
      const coord = AbsoluteCoordinate(row: 2, col: 3);
      expect(coord.row, equals(2));
      expect(coord.col, equals(3));
      const coord2 = AbsoluteCoordinate(row: 2, col: 3);
      expect(coord, equals(coord2));
      const coord3 = AbsoluteCoordinate(row: 3, col: 3);
      expect(coord, isNot(coord3));

      const coord4 = OffsetCoordinate(row: 2, col: 3);
      expect(coord, isNot(coord4));
    });

    test('Offsetoordinate', () {
      const coord = OffsetCoordinate(row: 2, col: 3);
      expect(coord.row, equals(2));
      expect(coord.col, equals(3));
      const coord2 = OffsetCoordinate(row: 2, col: 3);
      expect(coord, equals(coord2));
      const coord3 = OffsetCoordinate(row: 3, col: 3);
      expect(coord, isNot(coord3));

      const coord4 = AbsoluteCoordinate(row: 2, col: 3);
      expect(coord, isNot(coord4));

      expect(
        coord.absoluteFrom(const AbsoluteCoordinate(row: 1, col: 1)),
        equals(const AbsoluteCoordinate(row: 3, col: 4)),
      );
    });
  });

  group('IntegerBoard Tests', () {
    // Test case for addition of positive numbers
    test('create integer board and increment', () {
      final board = Board<int>(
        field: [
          [00, 01, 02],
          [10, 11, 12],
          [20, 21, 22],
        ],
      ); // Assuming Board is a class you want to test

      expect(board.boardWidth, equals(3));
      expect(board.boardHeight, equals(3));
      expect(board.getValueAt(row: 1, col: 1), equals(11));
      board.increment(
        row: 1,
        col: 1,
      );
      expect(board.getValueAt(row: 1, col: 1), equals(12));
    });
  });

  group('Boards that are not square', () {
    // 2 rows, 3 columns
    Board<String> wide() => Board<String>(
          field: [
            ['a', 'b', 'c'],
            ['d', 'e', 'f'],
          ],
        );

    test('report width as columns and height as rows', () {
      final board = wide();
      expect(board.boardWidth, 3);
      expect(board.boardHeight, 2);
    });

    test('know which squares are on the board', () {
      final board = wide();
      const inside = AbsoluteCoordinate(row: 1, col: 2);
      const belowBottom = AbsoluteCoordinate(row: 2, col: 0);
      expect(board.isOnboard(position: inside), isTrue);
      expect(board.containsPosition(inside), isTrue);
      expect(board.isOnboard(position: belowBottom), isFalse);
      expect(board.containsPosition(belowBottom), isFalse);
    });

    test('find neighbours in every column', () {
      final board = wide();
      expect(
        board.adjacent(const AbsoluteCoordinate(row: 0, col: 1)),
        unorderedEquals(const [
          AbsoluteCoordinate(row: 0, col: 0),
          AbsoluteCoordinate(row: 0, col: 2),
          AbsoluteCoordinate(row: 1, col: 1),
        ]),
      );
      expect(
        board.neighbours(const AbsoluteCoordinate(row: 1, col: 2)),
        hasLength(3),
      );
    });

    test('visit, find, group and copy every square', () {
      final board = wide();
      var visited = 0;
      board.forEach((_) => visited++);
      expect(visited, 6);
      expect(
        board.positionsOf('f'),
        [const AbsoluteCoordinate(row: 1, col: 2)],
      );
      expect(board.positionsOfAll().length, 6);
      expect(board.copy().toString(), board.toString());
    });

    test('Board.filled makes width columns and height rows', () {
      final board = Board.filled(width: 4, height: 2, fill: 0);
      expect(board.boardWidth, 4);
      expect(board.boardHeight, 2);
      expect(board.getRow(0).length, 4);
    });
  });

  group('AbsoluteCoordinate.compareTo', () {
    test('sorts top to bottom, then left to right', () {
      final squares = [
        const AbsoluteCoordinate(row: 1, col: 0),
        const AbsoluteCoordinate(row: 0, col: 2),
        const AbsoluteCoordinate(row: 0, col: 0),
        const AbsoluteCoordinate(row: 0, col: 1),
      ]..sort();
      expect(squares, const [
        AbsoluteCoordinate(row: 0, col: 0),
        AbsoluteCoordinate(row: 0, col: 1),
        AbsoluteCoordinate(row: 0, col: 2),
        AbsoluteCoordinate(row: 1, col: 0),
      ]);
    });

    test('returns 0 for the same square', () {
      const square = AbsoluteCoordinate(row: 3, col: 4);
      expect(square.compareTo(const AbsoluteCoordinate(row: 3, col: 4)), 0);
    });
  });
}
