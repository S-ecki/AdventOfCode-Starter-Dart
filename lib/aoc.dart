/// Helpers for solving Advent of Code puzzles in Dart.
///
/// Every solution and test needs only one import:
/// `import 'package:aoc/aoc.dart';`
///
/// That brings in this package's helpers (`Board`, `InputUtil`,
/// `ParseUtil`, `GenericDay` and the coordinate classes), the graph searches
/// in package:fs_graphs, package:collection, and parts of package:quiver.
/// See TOOLS.md for the full list.
library;

export 'package:collection/collection.dart';
export 'package:fs_graphs/fs_graphs.dart';
export 'package:quiver/core.dart';
export 'package:quiver/iterables.dart';
export 'package:quiver/strings.dart';

export 'src/board.dart';
export 'src/generic_day.dart';
export 'src/input_util.dart';
export 'src/parse_util.dart';
