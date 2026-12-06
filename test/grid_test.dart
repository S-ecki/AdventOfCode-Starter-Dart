// Imports only the grid barrel, to check it works without package:aoc/aoc.dart.
import 'package:aoc/grid.dart';
import 'package:test/test.dart';

void main() {
  group('equal values have equal hashes', () {
    test('AbsoluteCoordinate and OffsetCoordinate', () {
      const squares = [
        AbsoluteCoordinate(row: 1, col: 2),
        AbsoluteCoordinate(row: 1, col: 2),
        AbsoluteCoordinate(row: 2, col: 1),
      ];
      expect({...squares}, hasLength(2));
      expect(
        const OffsetCoordinate(row: -1, col: 0).hashCode,
        const OffsetCoordinate(row: -1, col: 0).hashCode,
      );
    });

    test('CoordinatePair ignores order', () {
      const a = AbsoluteCoordinate(row: 0, col: 0);
      const b = AbsoluteCoordinate(row: 1, col: 2);
      const forward = CoordinatePair(from: a, to: b);
      const backward = CoordinatePair(from: b, to: a);
      expect(forward, backward);
      expect(forward.hashCode, backward.hashCode);
      expect({forward, backward}, hasLength(1));
    });

    test('Transition keeps order', () {
      const a = AbsoluteCoordinate(row: 0, col: 0);
      const b = AbsoluteCoordinate(row: 1, col: 2);
      const there = Transition(from: a, to: b);
      const back = Transition(from: b, to: a);
      expect(there == back, isFalse);
      const moves = [there, Transition(from: a, to: b)];
      expect({...moves}, hasLength(1));
    });

    test('StepCoordinate uses both step and location', () {
      const square = AbsoluteCoordinate(row: 3, col: 4);
      const steps = [
        StepCoordinate(step: 1, location: square),
        StepCoordinate(step: 1, location: square),
        StepCoordinate(step: 2, location: square),
      ];
      expect({...steps}, hasLength(2));
    });
  });

  test('grid.dart exports boards and movement', () {
    final board = IntegerBoard.fromString('12\n34');
    const walker = OffsetOutboundTransition(
      from: AbsoluteCoordinate(row: 0, col: 0),
      to: OffsetCoordinate(row: 1, col: 1),
    );
    expect(board.getValueAtPosition(position: walker.moveBy(1).from), 4);
  });
}
