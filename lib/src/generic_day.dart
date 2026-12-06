import 'package:aoc/src/input_util.dart';
import 'package:meta/meta.dart';
import 'package:timing/timing.dart';

/// A solver for one part of a puzzle.
typedef SolveFunction = int Function();

/// An answer and how long it took to compute.
typedef SolutionWithDuration = (int, Duration);

/// Provides the [InputUtil] for given day and a [printSolutions] method to show
/// the puzzle solutions for given day.
///
/// Each `solutions/dayDD.dart` extends this and fills in [parseInput],
/// [solvePart1] and [solvePart2]. Answers are `int`; a puzzle with a text
/// answer needs a workaround.
abstract class GenericDay {
  /// Loads the input for [day] from `input/aocDD.txt`.
  GenericDay(this.day) : input = InputUtil(day);

  /// The puzzle day, 1 to 25.
  final int day;

  /// The puzzle input. Tests replace it with [inputForTesting].
  InputUtil input;

  /// This setter must only be used to mutate the input of an existing day
  /// implementation for testing purposes.
  /// Replaces the puzzle input with [example], usually the sample from the
  /// puzzle text.
  @visibleForTesting
  // ignore: avoid_setters_without_getters
  set inputForTesting(String example) =>
      input = InputUtil.fromMultiLineString(example);

  /// Converts [input] into whatever structure the solution needs.
  dynamic parseInput();

  /// Returns the answer to part 1.
  int solvePart1();

  /// Returns the answer to part 2.
  int solvePart2();

  /// Solves both parts and prints each answer with the time it took.
  void printSolutions() {
    final result1 = _solveAndTrackTime(solvePart1);
    final result2 = _solveAndTrackTime(solvePart2);

    print('-------------------------');
    print('         Day $day        ');
    print('Solution for part one: ${_formatResult(result1)}');
    print('Solution for part two: ${_formatResult(result2)}');
    print('\n');
  }

  SolutionWithDuration _solveAndTrackTime(SolveFunction solve) {
    final tracker = SyncTimeTracker();
    late final int solution;
    tracker.track(() => solution = solve());
    return (solution, tracker.duration);
  }

  String _formatResult(SolutionWithDuration result) {
    final (solution, duration) = result;
    return '$solution - Took ${duration.inMilliseconds} milliseconds';
  }
}
