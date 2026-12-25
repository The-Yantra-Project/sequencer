import 'package:sequencer_core/sequencer_core.dart';
import 'package:test/test.dart';

int at(int day, int hour) => day * slotsPerDay + hour * 2;

void main() {
  const task = Task(kind: 1, slots: 2, priority: 0, dueDay: 0, place: 1);

  group('buffer between items', () {
    final world = World()..occupy(at(0, 10), 2, meeting, 1);

    test('with no buffer a task may touch a meeting on either side', () {
      final starts = candidateStarts(task, world);
      expect(starts, containsAll([at(0, 9), at(0, 11)]));
    });

    test(
      'a buffer keeps whole empty slots on both sides, the same day only',
      () {
        final starts = candidateStarts(task, world, bufferSlots: 1);
        expect(starts, isNot(contains(at(0, 9))));
        expect(starts, isNot(contains(at(0, 11))));
        expect(starts, containsAll([at(0, 9) - 1, at(0, 11) + 1]));
      },
    );

    test('it does not reach across midnight', () {
      final late = World()..occupy(at(0, 23), 2, meeting, 1);
      final free = SlotRules(compileSlots(const []), firstWeekday: 1);
      const next = Task(kind: 1, slots: 2, priority: 0, dueDay: 1, place: 1);
      expect(
        candidateStarts(next, late, rules: free, bufferSlots: 3),
        contains(at(1, 0)),
      );
    });
  });

  test('the solver keeps the buffer between two tasks it places itself', () {
    const a = Item(
      id: 'a',
      task: Task(kind: 1, slots: 2, priority: 0, dueDay: 0),
    );
    const b = Item(
      id: 'b',
      task: Task(kind: 1, slots: 2, priority: 1, dueDay: 0),
    );
    int gap(int buffer) {
      final p = schedule(
        items: [a, b],
        fixed: World(),
        chooser: const EarliestFitChooser(),
        options: Options(bufferSlots: buffer),
      );
      final chunks = [for (final i in p.items) ...i.placed]
        ..sort((x, y) => x.start.compareTo(y.start));
      return chunks[1].start - (chunks[0].start + chunks[0].slots);
    }

    expect(gap(0), 0);
    expect(gap(2), 2);
  });
}
