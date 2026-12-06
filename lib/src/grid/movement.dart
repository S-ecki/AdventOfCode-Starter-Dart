// Moves between squares: where something is and which way it is heading.

import 'package:aoc/src/grid/coordinate.dart';
import 'package:meta/meta.dart';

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
