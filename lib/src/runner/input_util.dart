import 'dart:io';

import 'package:aoc/src/parsing/text.dart';

/// The puzzle input for one day, with helpers for splitting it up.
///
/// Reads `input/aocDD.txt`, where `DD` is the two digit day number. Tests
/// use [InputUtil.fromMultiLineString] with the example from the puzzle.
class InputUtil {
  /// The input for [day], read from `input/aocDD.txt` the first time it is
  /// used.
  ///
  /// Creating one never touches the file, so a test can replace the input
  /// with an example even when the input file is missing. A missing file
  /// throws a `PathNotFoundException` only when the input is actually read.
  InputUtil(int day) : _path = _createInputPath(day);

  /// Reads the entire input contents as one String.
  /// This is useful for parsing the test input.
  ///
  /// Example:
  /// ```dart
  /// final input = InputUtil.fromMultiLineString('''
  /// two1nine
  /// eightwothree
  /// abcone2threexyz
  /// xtwone3four
  /// 4nineeightseven2
  /// zoneight234
  /// 7pqrstsixteen''');
  /// final lines = input.getPerLine();
  /// ```
  InputUtil.fromMultiLineString(String input)
    : _path = null,
      _inputAsString = input;

  /// The file to read, or `null` when built from a string.
  final String? _path;

  // Filled in on first use.
  String? _inputAsString;
  List<String>? _inputAsList;

  static String _createInputPath(int day) {
    final dayString = day.toString().padLeft(2, '0');
    return './input/aoc$dayString.txt';
  }

  /// Returns input as one String.
  String get asString => _inputAsString ??= File(_path!).readAsStringSync();

  /// Reads the entire input contents as lines of text. See [splitLines].
  List<String> getPerLine() => _inputAsList ??= splitLines(asString);

  /// Splits the input on any run of spaces, tabs or newlines, ignoring
  /// whitespace at the start and end. Empty input gives an empty list.
  /// See [splitWords].
  List<String> getPerWhitespace() => splitWords(asString);

  /// Every whole number in the input. See [extractInts].
  List<int> getInts({bool negatives = true}) =>
      extractInts(asString, negatives: negatives);

  /// Splits the input String by given pattern.
  List<String> getBy(String pattern) {
    return asString.split(pattern);
  }

  /// Groups the input lines into paragraphs separated by blank lines.
  /// See [splitParagraphs].
  List<List<String>> getParagraphLines() => splitParagraphs(getPerLine());

  /// Turns [lines] into a grid of values. Same as [splitCells].
  List<List<T>> perLineToCells<T>(
    List<String> lines,
    String splitChars,
    T Function(String key) theFunc,
  ) => splitCells(lines, splitChars, theFunc);
}
