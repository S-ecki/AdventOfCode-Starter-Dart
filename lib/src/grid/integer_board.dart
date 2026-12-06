// Helpers for boards of integers.

import 'package:aoc/src/grid/board.dart';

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
