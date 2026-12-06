import 'dart:convert';

/// The lines of [text].
///
/// Accepts `\n` and `\r\n` line endings. A newline at the very end does not
/// add an empty last line, matching how the input file is read.
List<String> splitLines(String text) => LineSplitter.split(text).toList();

/// Groups [lines] into paragraphs separated by blank lines.
///
/// Each inner list holds the lines of one paragraph, such as the rules and
/// then the updates in a two part input. Every blank line ends the current
/// paragraph, so two blank lines in a row give an empty paragraph. A
/// paragraph still open at the end is kept only when it has lines.
List<List<String>> splitParagraphs(Iterable<String> lines) {
  final paragraphs = <List<String>>[];
  var paragraph = <String>[];
  for (final line in lines) {
    if (line.isNotEmpty) {
      paragraph.add(line);
    } else {
      paragraphs.add(paragraph);
      paragraph = <String>[];
    }
  }
  if (paragraph.isNotEmpty) {
    paragraphs.add(paragraph);
  }
  return paragraphs;
}

final _whitespace = RegExp(r'\s+');

/// Every word in [text], splitting on any run of spaces, tabs or newlines.
///
/// Whitespace at the start and end is ignored, so blank text gives an empty
/// list.
List<String> splitWords(String text) {
  final trimmed = text.trim();
  return trimmed.isEmpty ? [] : trimmed.split(_whitespace);
}

final _signedInt = RegExp(r'-?\d+');
final _unsignedInt = RegExp(r'\d+');

/// Every whole number in [text], ignoring everything between them.
///
/// `extractInts('p=0,4 v=3,-3')` is `[0, 4, 3, -3]`.
///
/// A `-` directly before a digit makes the number negative. Set
/// [negatives] to `false` when `-` is a separator, as in the range `3-7`:
/// `extractInts('3-7', negatives: false)` is `[3, 7]` where the default
/// would give `[3, -7]`.
List<int> extractInts(String text, {bool negatives = true}) =>
    (negatives ? _signedInt : _unsignedInt)
        .allMatches(text)
        .map((match) => int.parse(match[0]!))
        .toList();

/// Turns [lines] into a grid of values.
///
/// Splits each line on [separator] and converts every piece with [convert].
/// Use `''` as [separator] for one cell per character, or `' '` for space
/// separated numbers. The result can be passed to `Board(field: ...)`.
///
/// `splitCells(['12', '34'], '', int.parse)` is `[[1, 2], [3, 4]]`.
List<List<T>> splitCells<T>(
  Iterable<String> lines,
  String separator,
  T Function(String cell) convert,
) => [for (final line in lines) line.split(separator).map(convert).toList()];
