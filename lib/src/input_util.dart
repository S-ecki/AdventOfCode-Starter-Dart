import 'dart:io';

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
        _inputAsString = input,
        _inputAsList = input.split('\n');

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

  /// Reads the entire input contents as lines of text.
  List<String> getPerLine() =>
      _inputAsList ??= File(_path!).readAsLinesSync();

  /// Splits the input on any run of spaces, tabs or newlines, ignoring
  /// whitespace at the start and end. Empty input gives an empty list.
  List<String> getPerWhitespace() {
    final trimmed = asString.trim();
    return trimmed.isEmpty ? [] : trimmed.split(RegExp(r'\s+'));
  }

  /// Splits the input String by given pattern.
  List<String> getBy(String pattern) {
    return asString.split(pattern);
  }

  /// reads the input
  /// splits the lines into paragraphs whenever finds blank line
  /// Each outer list represents a paragraph or section
  /// Each inner list represents the lines in that section
  List<List<String>> getParagraphLines() {
    final lines = getPerLine();
    final allParagraphs = <List<String>>[];
    var paragraph = <String>[];
    for (final oneLine in lines) {
      if (oneLine.isNotEmpty) {
        paragraph.add(oneLine);
      } else {
        allParagraphs.add(paragraph);
        paragraph = <String>[];
      }
    }
    if (paragraph.isNotEmpty) {
      allParagraphs.add(paragraph);
    }
    return allParagraphs;
  }

  /// Turns lines into a grid of values.
  ///
  /// Splits each of [lines] on [splitChars] and converts every piece with
  /// [theFunc]. Use `''` as [splitChars] to make one cell per character, or
  /// `' '` for space separated numbers. The result can be passed to
  /// `Board(field: ...)`.
  List<List<T>> perLineToCells<T>(
    List<String> lines,
    String splitChars,
    T Function(String key) theFunc,
  ) {
    return lines
        .map((e) => e.split(splitChars))
        .map(
          (e) => e
              .map(
                (f) => theFunc(f)!,
              )
              .toList(),
        ) // List<List<T>> One Row
        .toList();
  }
}
