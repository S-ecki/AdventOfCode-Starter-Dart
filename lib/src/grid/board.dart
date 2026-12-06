// A rectangular grid of values.

import 'package:aoc/src/grid/coordinate.dart';
import 'package:quiver/iterables.dart';

/// A callback that takes a [Coordinate]
typedef VoidFieldCallback = void Function(AbsoluteCoordinate position);

/// A rectangular grid of values of type [T], stored as a list of rows.
///
/// * The data must be in row major order: `field[row][col]`.
/// * Every row must be the same length.
/// * The size cannot change after creation, but values can.
/// * Boards do not have to be square.
class Board<T> {
  /// Creates a board from rows of values, copying them so later changes to
  /// [field] do not affect the board.
  Board({required List<List<T>> field})
      // Future: Validate all rows are same length
      : assert(field.isNotEmpty, 'Field must not be empty'),
        assert(field[0].isNotEmpty, 'First position must not be empty'),
        // creates a deep copy by value from given field to prevent
        // unwanted side effects in the original board
        board = List<List<T>>.generate(
          field.length,
          (row) => List<T>.generate(field[0].length, (col) => field[row][col]),
        );

  /// A board [width] columns wide and [height] rows tall, every square set
  /// to [fill].
  factory Board.filled({
    required int width,
    required int height,
    required T fill,
  }) {
    final fillField = List<List<T>>.filled(height, List<T>.filled(width, fill));
    return Board<T>(field: fillField);
  }

  /// The squares, as `board[row][col]`.
  final List<List<T>> board;

  /// The number of columns.
  int get boardWidth => board[0].length;

  /// The number of rows.
  int get boardHeight => board.length;

  /// Returns the value at the given position.
  T getValueAtPosition({required Coordinate position}) {
    return board[position.row][position.col];
  }

  /// Returns the value at the given coordinates.
  T getValueAt({required int row, required int col}) =>
      getValueAtPosition(position: AbsoluteCoordinate(row: row, col: col));

  /// Sets the value at the given Position.
  void setValueAtPosition({required Coordinate position, required T value}) {
    board[position.row][position.col] = value;
  }

  /// Sets the value at the given coordinates.
  void setValueAt({required int row, required int col, required T value}) =>
      setValueAtPosition(
        position: AbsoluteCoordinate(row: row, col: col),
        value: value,
      );

  /// Whether [position] is a square on this board.
  bool isOnboard({required Coordinate position}) {
    return position.row >= 0 &&
        position.col >= 0 &&
        position.col < boardWidth &&
        position.row < boardHeight;
  }

  /// Returns the whole row with given row index.
  Iterable<T> getRow(int row) => board[row];

  /// Returns the whole column with given column index.
  Iterable<T> getColumn(int column) => board.map((row) => row[column]);

  /// Returns the minimum value in this field.
  T get minValue => min<T>(board.expand((element) => element))!;

  /// Returns the maximum value in this field.
  T get maxValue => max<T>(board.expand((element) => element))!;

  /// Executes the given callback for every position on this field.
  void forEach(VoidFieldCallback callback) {
    for (var row = 0; row < boardHeight; row++) {
      for (var col = 0; col < boardWidth; col++) {
        callback(AbsoluteCoordinate(row: row, col: col));
      }
    }
  }

  /// Executes the given callback for the passed in positions.
  void forPositions(
    Iterable<AbsoluteCoordinate> positions,
    VoidFieldCallback callback,
  ) {
    for (final position in positions) {
      callback(position);
    }
  }

  /// Returns the number of occurrences of given object in this Board.
  int count(T searched) => board
      .expand((element) => element)
      .fold<int>(0, (acc, elem) => elem == searched ? acc + 1 : acc);

  /// Every square holding [searched], top to bottom, left to right.
  Iterable<AbsoluteCoordinate> positionsOf(T searched) {
    final positions = List<List<AbsoluteCoordinate>>.generate(
      boardHeight,
      (row) => List<AbsoluteCoordinate>.generate(
        boardWidth,
        (col) => board[row][col] == searched
            ? AbsoluteCoordinate(row: row, col: col)
            : const AbsoluteCoordinate(row: -1, col: -1),
      )..removeWhere(
          (coordinate) =>
              coordinate == const AbsoluteCoordinate(row: -1, col: -1),
        ),
    ).expand((i) => i);

    return positions;
  }

  /// Returns all adjacent cells to the given position.
  /// This does **NOT** include diagonal neighbours.
  Iterable<AbsoluteCoordinate> adjacent(Coordinate target) {
    return <AbsoluteCoordinate>{
      AbsoluteCoordinate(row: target.row - 1, col: target.col),
      AbsoluteCoordinate(row: target.row, col: target.col + 1),
      AbsoluteCoordinate(row: target.row + 1, col: target.col),
      AbsoluteCoordinate(row: target.row, col: target.col - 1),
    }..removeWhere(
        (position) {
          return position.row < 0 ||
              position.col < 0 ||
              position.col >= boardWidth ||
              position.row >= boardHeight;
        },
      );
  }

  /// Returns all adjacent of a point that have the searched value
  /// This does **NOT** include diagonal neighbours.
  Iterable<AbsoluteCoordinate> adjacentWhere(Coordinate target, T searched) {
    return <AbsoluteCoordinate>{
      AbsoluteCoordinate(row: target.row - 1, col: target.col),
      AbsoluteCoordinate(row: target.row, col: target.col + 1),
      AbsoluteCoordinate(row: target.row + 1, col: target.col),
      AbsoluteCoordinate(row: target.row, col: target.col - 1),
    }
      ..removeWhere(
        (position) {
          return position.row < 0 ||
              position.col < 0 ||
              position.col >= boardWidth ||
              position.row >= boardHeight;
        },
      )
      ..removeWhere(
        (position) {
          return board[position.row][position.col] != searched;
        },
      );
  }

  /// Returns all positional neighbours of a point.
  /// This includes the adjacent **AND** diagonal neighbours.
  Iterable<AbsoluteCoordinate> neighbours(Coordinate target) {
    return <AbsoluteCoordinate>{
      AbsoluteCoordinate(row: target.row - 1, col: target.col),
      AbsoluteCoordinate(row: target.row - 1, col: target.col + 1),
      AbsoluteCoordinate(row: target.row, col: target.col + 1),
      AbsoluteCoordinate(row: target.row + 1, col: target.col + 1),
      AbsoluteCoordinate(row: target.row + 1, col: target.col),
      AbsoluteCoordinate(row: target.row + 1, col: target.col - 1),
      AbsoluteCoordinate(row: target.row, col: target.col - 1),
      AbsoluteCoordinate(row: target.row - 1, col: target.col - 1),
    }..removeWhere(
        (position) {
          return position.row < 0 ||
              position.col < 0 ||
              position.col >= boardWidth ||
              position.row >= boardHeight;
        },
      );
  }

  /// Returns all positional neighbours of a point that have the searched value
  /// This includes the adjacent **AND** diagonal neighbours.
  Iterable<AbsoluteCoordinate> neighboursWhere(Coordinate target, T searched) {
    //print('neighborsWhere ( target: $target, searched: $searched )');
    return <AbsoluteCoordinate>{
      AbsoluteCoordinate(row: target.row - 1, col: target.col),
      AbsoluteCoordinate(row: target.row - 1, col: target.col + 1),
      AbsoluteCoordinate(row: target.row, col: target.col + 1),
      AbsoluteCoordinate(row: target.row + 1, col: target.col + 1),
      AbsoluteCoordinate(row: target.row + 1, col: target.col),
      AbsoluteCoordinate(row: target.row + 1, col: target.col - 1),
      AbsoluteCoordinate(row: target.row, col: target.col - 1),
      AbsoluteCoordinate(row: target.row - 1, col: target.col - 1),
    }
      ..removeWhere(
        (position) {
          return position.row < 0 ||
              position.col < 0 ||
              position.col >= boardWidth ||
              position.row >= boardHeight;
        },
      )
      ..removeWhere(
        (position) {
          return board[position.row][position.col] != searched;
        },
      );
  }

  /// Returns a deep copy by value of this [Board].
  Board<T> copy() {
    final newField = List<List<T>>.generate(
      boardHeight,
      (row) => List<T>.generate(boardWidth, (col) => board[row][col]),
    );
    return Board<T>(field: newField);
  }

  @override
  String toString() {
    final result = StringBuffer();
    for (final row in board) {
      for (final elem in row) {
        result.write(elem.toString());
      }
      result.write('\n');
    }
    return result.toString();
  }

  /// Whether [proposedTarget] is a square on this board. Same as
  /// [isOnboard].
  bool containsPosition(AbsoluteCoordinate proposedTarget) {
    if (proposedTarget.row < 0 ||
        proposedTarget.col < 0 ||
        proposedTarget.row >= boardHeight ||
        proposedTarget.col >= boardWidth) {
      return false;
    }
    return true;
  }

  /// Every value on the board mapped to the squares that hold it.
  ///
  /// Pass [ignoreValue] to leave out a value, such as the `.` used for empty
  /// squares. Useful for grouping antennas or other markers by type.
  Map<T, List<AbsoluteCoordinate>> positionsOfAll({T? ignoreValue}) {
    final locations = <T, List<AbsoluteCoordinate>>{};
    for (var row = 0; row < boardHeight; row++) {
      for (var col = 0; col < boardWidth; col++) {
        // what value is at this location in the board?
        final locationValue = getValueAt(row: row, col: col);
        if (ignoreValue == null || locationValue != ignoreValue) {
          // if no entry already in return map then add the empty collection
          if (!locations.containsKey(locationValue)) {
            locations[locationValue] = <AbsoluteCoordinate>[];
          }
          // add this location to the location list for this value
          locations[locationValue]!.add(AbsoluteCoordinate(row: row, col: col));
        }
      }
    }
    return locations;
  }
}
