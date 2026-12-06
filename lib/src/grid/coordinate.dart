// Positions on a 2D grid. (row, col) with row 0 at the top and col 0 at
// the left.

import 'package:meta/meta.dart';

/// A (row, col) pair. Base class for [AbsoluteCoordinate], a square on a
/// `Board`, and [OffsetCoordinate], a step or direction between squares.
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
  int get hashCode => Object.hash(row, col);

  @override
  String toString() {
    return '{ "row": $row , "col": $col}';
  }
}

/// A specific square on a `Board`.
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
  @override
  int compareTo(AbsoluteCoordinate other) {
    if (row != other.row) return row.compareTo(other.row);
    return col.compareTo(other.col);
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
  // Order does not matter, to agree with ==.
  int get hashCode => Object.hashAllUnordered([from, to]);

  @override
  String toString() {
    return '{ "from": $from , "to": $to}';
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
  int get hashCode => Object.hash(step, location.row, location.col);

  @override
  String toString() {
    return '{ "step": $step, "row": ${location.row} , "col": ${location.col}}';
  }
}
