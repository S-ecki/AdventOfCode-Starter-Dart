// Rules for squares that redirect movement, such as mirrors and splitters.

import 'package:aoc/src/grid/coordinate.dart';
import 'package:meta/meta.dart';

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
