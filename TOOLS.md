# Tools available for Advent of Code solutions

Everything you can use when solving a puzzle, grouped by the kind of problem it helps with. The helpers live in `lib/src/` and each solution and test gets most of it from one import:

```dart
import 'package:aoc/aoc.dart';
```

That brings in this repo's helpers, `GenericDay`, [`package:collection`](https://pub.dev/packages/collection), the graph searches in [`fs_graphs`](#graphs-and-shortest-paths) and parts of [`package:quiver`](https://pub.dev/packages/quiver). The few extra algorithms in [`package:graphs`](#from-packagegraphs) need one more step.

Sections:

- [Daily workflow](#daily-workflow)
- [Reading the input](#reading-the-input)
- [Grids and boards](#grids-and-boards)
- [Graphs and shortest paths](#graphs-and-shortest-paths)
- [Lists, maps and strings](#lists-maps-and-strings)
- [Gotchas](#gotchas)
- [Not available yet](#not-available-yet)

## Daily workflow

| Tool | What it does |
| --- | --- |
| `dart run day_generator.dart <day>` | Creates `solutions/dayDD.dart` and `test/dayDD_test.dart`, adds the day to `solutions/index.dart`, and downloads your input to `input/aocDD.txt`. Change the `year` constant at the top each year. |
| `getSessionToken()` | Asks for your adventofcode.com `session` cookie once and saves it in `.dart_tool/aoc/.session_token`. Delete that file when it expires. |
| `GenericDay` | Base class for each day. Fill in `parseInput()`, `solvePart1()` and `solvePart2()`. Answers are usually `int`; declare `String solvePart2()` for text answers like `co,de,ka,ta`. |
| `GenericDay.input` | The day's `InputUtil`. |
| `GenericDay.inputForTesting = '...'` | Replaces the input with the puzzle's example, for tests. |
| `GenericDay.printSolutions()` | Solves both parts and prints each answer with how long it took. |
| `dart run main.dart` | Runs the days listed in `main.dart`. `-a` runs all of them. |
| `test/dayDD_test.dart` | Fill in the example input and answers; add your real answers later to catch regressions. |

## Reading the input

`InputUtil`, available as `input` inside a day. `GenericDay` and `InputUtil` are also available on their own with `import 'package:aoc/runner.dart';`.

| Tool | Returns |
| --- | --- |
| `asString` | The whole input as one string. |
| `getPerLine()` | One string per line. |
| `getParagraphLines()` | Groups of lines separated by blank lines, such as rules then updates. |
| `getBy(pattern)` | The input split on `pattern`, such as `','`. |
| `getInts()` | Every whole number in the input. See `extractInts` below. |
| `perLineToCells(lines, splitChars, convert)` | A grid: each line split on `splitChars` (`''` for one cell per character) and converted. Pass the result to `Board(field: ...)`. |
| `getPerWhitespace()` | Every word or number, splitting on any run of spaces, tabs or newlines. |
| `InputUtil.fromMultiLineString(text)` | An `InputUtil` built from a string, for tests. Its lines are split the same way as the input file. |

The same parsing works on any string or list of lines, such as one line or one paragraph, as plain functions. These and `ParseUtil` are also available on their own with `import 'package:aoc/parsing.dart';`.

| Tool | Returns |
| --- | --- |
| `splitLines(text)` | One string per line. Accepts `\r\n`; a final newline doesn't add an empty line. |
| `splitParagraphs(lines)` | Groups of lines separated by blank lines. |
| `splitWords(text)` | Every word, splitting on any run of whitespace. |
| `extractInts(text)` | Every whole number, ignoring the text around them: `extractInts('p=0,4 v=3,-3')` is `[0, 4, 3, -3]`. Pass `negatives: false` when `-` is a separator, as in `3-7`. |
| `splitCells(lines, separator, convert)` | A grid: each line split on `separator` (`''` for one cell per character) and converted. Pass the result to `Board(field: ...)`. |

`ParseUtil`:

| Tool | Returns |
| --- | --- |
| `ParseUtil.stringListToIntList(strings)` | `int.parse` on every string. |
| `ParseUtil.binaryToDecimal('1011')` | `11`. |

## Grids and boards

All of these are also available on their own with `import 'package:aoc/grid.dart';`.

### `Board<T>`

A rectangular grid stored as `board[row][col]`, with row 0 at the top. The size is fixed; values can change.

| Tool | What it does |
| --- | --- |
| `Board(field: rows)` | Builds a board from a list of rows, copying them. |
| `Board.filled(width:, height:, fill:)` | A board with every square set to `fill`. |
| `IntegerBoard.fromString('123\n456')` | A `Board<int>` from lines of digits. `unparsableValue:` replaces non-digits. |
| `getValueAt(row:, col:)` / `getValueAtPosition(position:)` | Read a square. |
| `setValueAt(...)` / `setValueAtPosition(...)` | Change a square. |
| `increment(row:, col:)` | Adds 1 to an `int` square. |
| `getRow(row)` / `getColumn(col)` | One row or column. |
| `isOnboard(position:)` / `containsPosition(position)` | Whether a square is on the board. |
| `adjacent(square)` | The up to 4 squares above, below, left and right. |
| `neighbours(square)` | The up to 8 squares around, including diagonals. |
| `adjacentWhere(square, value)` / `neighboursWhere(square, value)` | The same, but only squares holding `value`. |
| `positionsOf(value)` | Every square holding `value`. |
| `positionsOfAll(ignoreValue:)` | Every value mapped to the squares holding it, such as antennas grouped by frequency. |
| `count(value)` | How many squares hold `value`. |
| `minValue` / `maxValue` | Smallest and largest value. |
| `forEach(callback)` / `forPositions(squares, callback)` | Run code for every square, or for a list of squares. |
| `copy()` | An independent copy. |
| `toString()` | The grid as text, one line per row. |

### Positions and movement

| Tool | What it is |
| --- | --- |
| `AbsoluteCoordinate(row:, col:)` | A square on a board. `offsetTo(other)` gives the step to another square. `compareTo` sorts top to bottom, then left to right. |
| `OffsetCoordinate(row:, col:)` | A step or direction, such as `(-1, 0)` for up. `invert` reverses it; `absoluteFrom(square)` applies it. |
| `OffsetOutboundTransition(from: square, to: direction)` | Something standing on a square facing a direction, like a guard. `moveBy(n, wrapWidth:, wrapHeight:)` walks it forward, optionally wrapping around the edges. |
| `OffsetInboundTransition(from: direction, to: square)` | Arriving at a square from a direction. |
| `Transition(from:, to:)` | A directed move between any two coordinates. |
| `CoordinatePair(from:, to:)` | Two squares where order does not matter: `(a, b)` equals `(b, a)` and they count once in a `Set` or `Map`. `from` and `to` keep the order given, so `offset()` is the step from `from` to `to`. |
| `SquareTransitionDefs` / `EntryExitsTransitionDef` | Rules for how a square redirects movement, such as a mirror turning a beam: for each way in, the ways out. |
| `StepCoordinate(step:, location:)` | A position plus a step number, for recording when a square was reached. |

## Graphs and shortest paths

### Searches in `fs_graphs`

From [fs-dart-tools](https://github.com/freemansoft/fs-dart-tools/tree/main/packages/graphs), included through `package:aoc/aoc.dart`. It is a git dependency in `pubspec.yaml`, pinned to a commit; change the `ref` there to pick up newer versions.

None of these need a graph object. Each takes an `edges` function that returns a node's neighbors, so a grid, a `(position, facing)` state, or a `Map` of connections can all be searched directly. Weighted searches take `(neighbor, cost)` records.

| Tool | Use it for |
| --- | --- |
| `breadthFirstSearch(starts, edges, isGoal:, maxDistance:)` | Fewest steps when every move costs the same: mazes, flood fills, "reachable in 64 steps". |
| `dijkstra(starts, edges, isGoal:, maxDistance:)` | Lowest total cost when moves cost different amounts, such as turning costing 1000. |
| `aStar(starts, edges, heuristic:, isGoal:)` | Like `dijkstra` but faster, given an estimate of the remaining cost, such as Manhattan distance. |
| `longestSimplePath(start, edges, isGoal:)` | The most expensive route that never revisits a node. Brute force; shrink the graph with `contractGraph` first. |
| `contractGraph(keep, edges)` | Collapses corridors into single weighted edges between junctions. |
| `maximalCliques(nodes, neighbors)` | Every group where all members connect to each other. |
| `maximumClique(nodes, neighbors)` | The largest such group, such as the biggest LAN party. |

`breadthFirstSearch`, `dijkstra` and `aStar` return a `PathSearchResult` that keeps every equally cheap route:

| Tool | Returns |
| --- | --- |
| `goalDistance` | Cost to the nearest goal. |
| `goals` | Every goal tied for the lowest cost, such as the end square reached facing two directions. |
| `path` / `pathTo(node)` | One cheapest path. |
| `allPathsTo(node)` | Every cheapest path. Can be huge. |
| `nodesOnShortestPaths()` | Every node on any cheapest path to the goals, such as "how many tiles are on a best path". |
| `distanceTo(node)` / `distances` | Shortest distance to one node, or all of them. |
| `predecessorsOf(node)` | The nodes just before `node` on cheapest paths. |

### Graph storage in `fs_graphs`

Only needed when a puzzle gives an explicit list of connections and a plain `Map<String, Set<String>>` isn't enough.

| Tool | What it is |
| --- | --- |
| `DirectedGraphAdjacencyList` | Each node mapped to the nodes it points to. `nodesNextTo(node)` works as an `edges` function. |
| `AdjacencyMatrix` | A table of edges with data in each cell. Supports directed and undirected edges and nodes with no edges. |
| `DirectedGraphEdgeList` / `UndirectedGraphEdgeList` | A set of `GraphEdge`s, each with optional data such as a weight. |
| `GraphNode(id:, data:)` | A node identified by a string id. |

### From `package:graphs`

Already downloaded because `fs_graphs` depends on it. To use it, add `graphs: ^2.3.2` under `dependencies` in `pubspec.yaml` and `import 'package:graphs/graphs.dart';` in the solution.

| Tool | Use it for |
| --- | --- |
| `topologicalSort(nodes, edges)` | Ordering things that must come before other things, such as page ordering rules. |
| `stronglyConnectedComponents(nodes, edges)` | Groups of nodes that can all reach each other. With two-way edges, these are the connected regions. |
| `transitiveClosure(nodes, edges)` | Everything reachable from each node. |
| `shortestPath(start, target, edges)` | One shortest unweighted path. `breadthFirstSearch` does more. |

## Lists, maps and strings

From `package:collection`, via `package:aoc/aoc.dart`:

| Tool | What it does |
| --- | --- |
| `.sum`, `.average`, `.max`, `.min` | On lists of numbers. |
| `.sorted((a, b) => a.compareTo(b))`, `.sortedBy((x) => key)` | Sorted copies. For `int` keys write `sortedBy<num>(...)`. |
| `.groupListsBy((x) => key)`, `.groupSetsBy(...)`, `.groupFoldBy(...)` | Group items by a key. |
| `.mapIndexed((i, x) => ...)`, `.whereIndexed(...)`, `.forEachIndexed(...)` | Work with each item and its index. |
| `.slices(n)` | Chunks of `n` items. |
| `.splitBefore(...)`, `.splitAfter(...)`, `.splitBetween(...)` | Split a list where a condition holds. |
| `.flattened` | A list of lists as one list. |
| `.firstWhereOrNull(...)` | The first match, or `null`. |
| `HeapPriorityQueue` | A priority queue, for writing your own Dijkstra-style search. |
| `binarySearch`, `lowerBound` | Search a sorted list. |
| `ListEquality`, `DeepCollectionEquality` | Compare lists and nested collections by value. |

From `package:quiver`, via `package:aoc/aoc.dart`:

| Tool | What it does |
| --- | --- |
| `range(start, stop, step)` | Numbers from `start` up to, but not including, `stop`. |
| `zip([a, b])` | Pairs up items from several lists. |
| `enumerate(list)` | Each item with its index. |
| `partition(list, n)` | Chunks of `n` items. |
| `cycle(list)` | Repeats a list forever. |
| `min(list)`, `max(list)`, `extent(list)` | Smallest, largest, or both, for anything comparable. |
| `isBlank(s)`, `isNotBlank(s)` | Whether a string is empty or only whitespace. |
| `loop(s, from, to)`, `center(s, width, fill)` | Wrapping substrings, and centering. To reverse a string use `s.split('').reversed.join()`. |

## Gotchas

- **`isEmpty` in tests:** `package:aoc/aoc.dart` exports quiver's `isEmpty(String)`, and `package:test` has an `isEmpty` matcher. A test that imports both can't use `isEmpty` unprefixed; write `equals(<String>[])` or `hasLength(0)` instead, or `import 'package:aoc/aoc.dart' hide isEmpty;`.
- **`sortedBy` with `int` keys:** write `sortedBy<num>(...)`, because `int` is `Comparable<num>` rather than `Comparable<int>`.

## Not available yet

Puzzle types from 2023 and 2024 that still need writing by hand:

- A `Direction` type with turn left, turn right and reverse.
- Board transpose, rotate and flip; a board that wraps around infinitely; a sparse board stored as a map.
- Flood-fill regions with area, perimeter and number of sides.
- Polygon area (shoelace formula) and Pick's theorem.
- `gcd` and `lcm` over a list, the Chinese remainder theorem, and modular arithmetic.
- Cycle detection that can jump ahead to step 1,000,000,000.
- `memoize` for recursive counting.
- Splitting, merging and mapping ranges of numbers.
- Extrapolating a sequence, and fitting a quadratic through sample points.
- Combinations, permutations and pairs.
- A counter (`Counter`) and a map with a default value (`DefaultMap`).
- 3D positions and box overlap.
- Line intersection and solving equations exactly.
- Minimum cut of a graph (Stoer–Wagner).
