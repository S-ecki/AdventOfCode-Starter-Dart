import 'package:meta/meta.dart';
import 'package:quiver/iterables.dart';


// A 2D game board (or playing field) plus the coordinate and movement
// classes used with it. Positions are (row, col) with row 0 at the top and
// col 0 at the left.

/// A (row, col) pair. Base class for [AbsoluteCoordinate], a square on a
/// [Board], and [OffsetCoordinate], a step or direction between squares.
///
/// Coordinates of different subclasses are never equal, even with the same
/// row and col.
@immutable
abstract class Coordinate {
  /// Creates a coordinate at [row], [col].
  const Coordinate({required this.row, required this.col});

  /// Row index, counting down from 0 at the top.
  final int row;

  /// Column index, counting right from 0 at the left.
  final int col;

  @override
  bool operator ==(Object other) =>
      other is Coordinate &&
      other.runtimeType == runtimeType &&
      other.row == row &&
      other.col == col;

  @override
  int get hashCode => 'row:$row,col:$col'.hashCode;

  @override
  String toString() {
    return '{ "row": $row , "col": $col}';
  }
}

/// A specific square on a [Board].
class AbsoluteCoordinate extends Coordinate
    implements Comparable<AbsoluteCoordinate> {
  /// The square at [row], [col].
  const AbsoluteCoordinate({required super.row, required super.col});

  /// The step from this square to [relativeTo].
  ///
  /// Applying the result to this square with
  /// [OffsetCoordinate.absoluteFrom] gives back [relativeTo].
  OffsetCoordinate offsetTo(AbsoluteCoordinate relativeTo) =>
      OffsetCoordinate(row: relativeTo.row - row, col: relativeTo.col - col);

  @override
  // ignore: hash_and_equals
  bool operator ==(Object other) =>
      other is AbsoluteCoordinate &&
      other.runtimeType == runtimeType &&
      other.row == row &&
      other.col == col;

  /// Orders squares top to bottom, then left to right.
  ///
  /// Known issue: squares in the same row with different columns always
  /// compare as `1`, so sorting within a row is wrong.
  @override
  int compareTo(AbsoluteCoordinate other) {
    if (row < other.row) return -1;
    if (row > other.row) return 1;
    if (col < other.col) return 1;
    if (col > other.col) return 1;
    return 0;
  }
}

/// A step or direction, such as `(-1, 0)` for up, rather than a square.
class OffsetCoordinate extends Coordinate {
  /// A step of [row] rows and [col] columns.
  const OffsetCoordinate({required super.row, required super.col});

  @override
  // ignore: hash_and_equals
  bool operator ==(Object other) =>
      other is OffsetCoordinate &&
      other.runtimeType == runtimeType &&
      other.row == row &&
      other.col == col;

  /// The opposite step, pointing back the way this one came.
  OffsetCoordinate get invert => OffsetCoordinate(row: row * -1, col: col * -1);

  /// The square reached by taking this step from [relativeTo].
  AbsoluteCoordinate absoluteFrom(AbsoluteCoordinate relativeTo) =>
      AbsoluteCoordinate(row: relativeTo.row + row, col: relativeTo.col + col);
}

/// A move into or out of a square: a [from] and a [to], each either an
/// [AbsoluteCoordinate] or an [OffsetCoordinate].
///
/// Direction matters: swapping [from] and [to] gives a different transition.
@immutable
class Transition<IT extends Coordinate, OT extends Coordinate> {
  /// A move from [from] to [to].
  const Transition({required this.from, required this.to});

  /// Where the move starts, as a square or as a step.
  final IT from;

  /// Where the move ends, as a square or as a step.
  final OT to;

  @override
  bool operator ==(Object other) =>
      other is Transition<IT, OT> &&
      other.runtimeType == runtimeType &&
      other.from == from &&
      other.to == to;

  @override
  int get hashCode => 'from:$from,to:$to'.hashCode;

  @override
  String toString() {
    return '{ "from": $from , "to": $to}';
  }
}

/// Two squares where order does not matter: `(a, b)` equals `(b, a)`.
///
/// Useful for counting each pair of squares once, such as pairs of antennas.
@immutable
class CoordinatePair {
  /// A pair of squares.
  const CoordinatePair({required this.from, required this.to});

  /// One square of the pair.
  final AbsoluteCoordinate from;

  /// The other square of the pair.
  final AbsoluteCoordinate to;

  /// The step from [from] to [to].
  OffsetCoordinate offset() {
    return from.offsetTo(to);
  }

  // consider reveresed pairs as equivalent for ==
  @override
  bool operator ==(Object other) =>
      other is CoordinatePair &&
      other.runtimeType == runtimeType &&
      ((other.from == from && other.to == to) ||
          (other.from == to && other.to == from));

  @override
  int get hashCode => 'from:$from,to:$to'.hashCode;

  @override
  String toString() {
    return '{ "from": $from , "to": $to}';
  }
}

/// Arriving at square [to] from the direction [from].
///
/// `from: (-1, -2), to: (3, 4)` means the move came from square (2, 2).
class OffsetInboundTransition
    extends Transition<OffsetCoordinate, AbsoluteCoordinate> {
  /// Arriving at [to] from direction [from].
  const OffsetInboundTransition({required super.from, required super.to});
  @override
  String toString() {
    return '{ "relative": $from , "into": $to}';
  }
}

/// Standing on square [from] and heading in direction [to].
///
/// `from: (3, 4), to: (-1, -2)` ends on square (2, 2) after one move. This is
/// the usual way to track something walking a board, like a guard or robot.
class OffsetOutboundTransition
    extends Transition<AbsoluteCoordinate, OffsetCoordinate> {
  /// On square [from], heading in direction [to].
  const OffsetOutboundTransition({required super.from, required super.to});

  /// Moves [count] steps in the current direction, keeping the direction.
  ///
  /// When [wrapWidth] or [wrapHeight] is greater than 0, moving off one edge
  /// comes back on the opposite edge, as on a torus.
  OffsetOutboundTransition moveBy(
    int count, {
    int wrapWidth = 0,
    int wrapHeight = 0,
  }) {
    var newRow = from.row + count * to.row;
    var newCol = from.col + count * to.col;
    if (wrapWidth > 0) {
      if (newCol < 0) {
        newCol = newCol + ((newCol.abs() ~/ wrapWidth) * wrapWidth) + wrapWidth;
      }
      if (newCol >= wrapWidth) newCol = newCol % wrapWidth;
    }
    if (wrapHeight > 0) {
      if (newRow < 0) {
        newRow =
            newRow + ((newRow.abs() ~/ wrapHeight) * wrapHeight) + wrapHeight;
      }
      if (newRow >= wrapHeight) newRow = newRow % wrapHeight;
    }

    return OffsetOutboundTransition(
      from: AbsoluteCoordinate(
        row: newRow,
        col: newCol,
      ),
      to: to,
    );
  }

  @override
  String toString() {
    return '{ "from": $from , "relative": $to}';
  }
}

/// an entry path and the relative exit paths for that entry
/// used to define possible exits based on inbound transition
///
/// @param type used for debugging.
/// @param from the entry vector
/// @param to a list of possible exits
///
@immutable
class EntryExitsTransitionDef {
  /// Entering from direction [from] leaves through each of [to].
  const EntryExitsTransitionDef({
    required this.type,
    required this.from,
    required this.to,
  });

  /// A label used only for logging and debugging.
  final String type;

  /// The direction the move comes in from.
  final OffsetCoordinate from;

  /// Every direction the move can leave by. A splitter has more than one.
  final List<OffsetCoordinate> to;

  @override
  String toString() {
    return '{"from": $from , "to": $to}';
  }
}

/// How a kind of square redirects movement: for each way in, the ways out.
///
/// For example a `/` mirror turns a beam arriving from the left upward.
/// Build one per symbol on the board and look moves up by symbol.
class SquareTransitionDefs {
  /// The rules for squares showing [symbol].
  const SquareTransitionDefs({required this.symbol, required this.allDefs});

  /// The character on the board these rules apply to.
  final String symbol;

  /// One entry per direction a move can arrive from.
  final List<EntryExitsTransitionDef> allDefs;

  @override
  String toString() {
    return '"$symbol" $allDefs';
  }
}

/// A position together with a number, usually the step it was reached on.
///
/// Two values are equal only when both the position and [step] match.
@immutable
class StepCoordinate {
  /// [location] reached at [step].
  const StepCoordinate({required this.step, required this.location});

  /// The step number, depth or other counter for this position.
  final int step;

  /// The position.
  final Coordinate location;

  @override
  bool operator ==(Object other) =>
      other is StepCoordinate &&
      other.runtimeType == runtimeType &&
      other.location.row == location.row &&
      other.location.col == location.col &&
      other.step == step;

  @override
  int get hashCode =>
      'step:$step row:${location.row},col:${location.col}'.hashCode;

  @override
  String toString() {
    return '{ "step": $step, "row": ${location.row} , "col": ${location.col}}';
  }
}

/// A callback that takes a [Coordinate]
typedef VoidFieldCallback = void Function(AbsoluteCoordinate position);

/// A rectangular grid of values of type [T], stored as a list of rows.
///
/// * The data must be in row major order: `field[row][col]`.
/// * Every row must be the same length.
/// * The size cannot change after creation, but values can.
///
/// Known issue: [boardWidth] returns the number of rows and [boardHeight]
/// the number of columns. On boards that are not square, every method that
/// uses them gets the wrong limits: [isOnboard], [containsPosition],
/// [adjacent], [adjacentWhere], [neighbours], [neighboursWhere], [forEach],
/// [positionsOf], [positionsOfAll] and [copy]. Some of these throw a
/// [RangeError]. Square boards work correctly.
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

  /// Intended to be the number of columns. See the known issue on [Board].
  int get boardWidth => board.length;

  /// Intended to be the number of rows. See the known issue on [Board].
  int get boardHeight => board[0].length;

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

/// Extension for [Board]s where `T` is of type [int].
extension IntegerBoard on Board<int> {
  /// Adds 1 to the value at [row], [col].
  dynamic increment({required int row, required int col}) =>
      setValueAt(row: row, col: col, value: getValueAt(row: row, col: col) + 1);

  /// Builds a board from lines of single digits, such as `"123\n456"`.
  ///
  /// Characters that are not digits become [unparsableValue]; without it
  /// they throw a [FormatException]. Call as `IntegerBoard.fromString(...)`.
  static Board<int> fromString(String string, {int? unparsableValue}) {
    final lines = string
        .split('\n')
        .map(
          (line) => line
              .trim()
              .split('')
              .map(
                (e) => int.tryParse(e) != null
                    ? int.parse(e)
                    : (unparsableValue ?? int.parse(e)),
              )
              .toList(),
        )
        .toList();
    return Board(field: lines);
  }
}
