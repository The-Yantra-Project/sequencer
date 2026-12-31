import 'dart:math';

import 'package:sequencer_core/sequencer_core.dart';
import 'package:test/test.dart';

import 'solver_helpers.dart';

const home = 0, office = 1, gym = 2, other = 3;
const drive = 0, transit = 1;

void main() {
  group('TravelTimes', () {
    test('rounds minutes up to whole slots', () {
      final t = TravelTimes(
        minutes: {
          const TravelKey(office, gym, transit): 25,
          const TravelKey(office, other, transit): 31,
          const TravelKey(home, other, drive): 60,
        },
      );
      expect(t.slots(office, gym, transit), 1);
      expect(t.slots(office, other, transit), 2);
      expect(t.slots(home, other, drive), 2);
      expect(t.slots(office, office, transit), 0);
    });

    test('falls back to the estimate and says so', () {
      const t = TravelTimes();
      expect(t.slots(home, office, transit), 1);
      expect(t.sourceOf(home, office, transit), TravelSource.estimate);
      final p = TravelTimes(
        minutes: {const TravelKey(home, office, transit): 20},
      );
      expect(p.sourceOf(home, office, transit), TravelSource.provider);
    });

    test('long trips need a decision until a rule exists', () {
      const key = TravelKey(home, other, drive);
      final t = TravelTimes(minutes: {key: 190});
      expect(t.needsDecision(home, other, drive), isTrue);
      expect(t.pending([home, office, other], [drive]), [key]);
      expect(t.slots(home, other, drive), 7);

      final fixed = t.withRule(
        key,
        const TravelRule(TravelPolicy.fixed, fixedMinutes: 120),
      );
      expect(fixed.needsDecision(home, other, drive), isFalse);
      expect(fixed.slots(home, other, drive), 4);
      expect(fixed.sourceOf(home, other, drive), TravelSource.fixed);

      final none = t.withRule(key, const TravelRule(TravelPolicy.none));
      expect(none.slots(home, other, drive), 0);
      final full = t.withRule(key, const TravelRule(TravelPolicy.full));
      expect(full.slots(home, other, drive), 7);
      expect(full.needsDecision(home, other, drive), isFalse);
    });
  });

  group('candidate slots use the real travel time', () {
    test('a longer trip removes slots the estimate would allow', () {
      final world = World()..occupy(20, 2, meeting, office);
      const task = Task(
        kind: 2,
        slots: 2,
        priority: 0,
        dueDay: 0,
        place: gym,
        mode: transit,
      );
      final estimate = candidateStarts(task, world);
      final slow = candidateStarts(
        task,
        world,
        times: TravelTimes(
          minutes: {
            const TravelKey(office, gym, transit): 90,
            const TravelKey(gym, office, 0): 90,
          },
        ),
      );
      expect(estimate, contains(23));
      expect(slow, isNot(contains(23)));
      expect(slow, isNot(contains(24)));
      expect(slow, contains(25));
      expect(slow.length, lessThan(estimate.length));
    });
  });

  group('planTravel', () {
    Proposal plan(List<Item> items, World fixed, TravelTimes t) => schedule(
      items: items,
      fixed: fixed,
      chooser: const EarliestFitChooser(),
      options: Options(travel: t),
    );

    test('adds a block ending when the next item starts', () {
      final fixed = World()..occupy(14, 8, meeting, office);
      final items = [
        const Item(
          id: 'gym',
          task: Task(
            kind: 2,
            slots: 2,
            priority: 0,
            dueDay: 0,
            place: gym,
            mode: transit,
          ),
        ),
      ];
      final t = TravelTimes(
        minutes: {const TravelKey(office, gym, transit): 45},
      );
      final p = plan(items, fixed, t);
      final blocks = planTravel(p, t);
      final gymStart = p.items.single.placed.single.start;
      expect(gymStart, 24);
      final toGym = blocks.singleWhere((b) => b.toId == 'gym');
      expect(toGym.chunk, const Chunk(22, 2));
      expect(toGym.minutes, 45);
      expect(toGym.source, TravelSource.provider);
      expect(toGym.infeasible, isFalse);
    });

    test('no block between items at the same place', () {
      final items = [
        const Item(
          id: 'a',
          task: Task(kind: 1, slots: 2, priority: 0, dueDay: 0, place: office),
        ),
        const Item(
          id: 'b',
          task: Task(kind: 1, slots: 2, priority: 1, dueDay: 0, place: office),
        ),
      ];
      final p = plan(items, World(), const TravelTimes());
      expect(planTravel(p, const TravelTimes()), isEmpty);
    });

    test('a rule of none reserves nothing and adds no block', () {
      const key = TravelKey(office, gym, transit);
      final t = TravelTimes(
        minutes: {key: 200},
        rules: {key: const TravelRule(TravelPolicy.none)},
      );
      final fixed = World()..occupy(14, 8, meeting, office);
      final items = [
        const Item(
          id: 'gym',
          task: Task(
            kind: 2,
            slots: 2,
            priority: 0,
            dueDay: 0,
            place: gym,
            mode: transit,
          ),
        ),
      ];
      final p = plan(items, fixed, t);
      expect(p.items.single.placed.single.start, 22);
      expect(planTravel(p, t).where((b) => b.toId == 'gym'), isEmpty);
    });

    test('a fixed rule reserves the fixed time', () {
      const key = TravelKey(office, gym, transit);
      final t = TravelTimes(
        minutes: {key: 200},
        rules: {key: const TravelRule(TravelPolicy.fixed, fixedMinutes: 60)},
      );
      final fixed = World()..occupy(14, 8, meeting, office);
      final items = [
        const Item(
          id: 'gym',
          task: Task(
            kind: 2,
            slots: 2,
            priority: 0,
            dueDay: 0,
            place: gym,
            mode: transit,
          ),
        ),
      ];
      final p = plan(items, fixed, t);
      expect(p.items.single.placed.single.start, 24);
      final b = planTravel(p, t).singleWhere((b) => b.toId == 'gym');
      expect(b.chunk, const Chunk(22, 2));
      expect(b.source, TravelSource.fixed);
    });

    test('two fixed events with too little time between them are flagged', () {
      final fixed = World()
        ..occupy(20, 2, meeting, office)
        ..occupy(22, 2, meeting, other);
      final p = plan(const [], fixed, const TravelTimes());
      final blocks = planTravel(p, const TravelTimes());
      expect(blocks.single.infeasible, isTrue);
    });

    test('moving a task removes its old travel block and adds a new one', () {
      final fixed = World()..occupy(14, 8, meeting, office);
      const t = TravelTimes();
      final first = plan(
        [
          const Item(
            id: 'gym',
            task: Task(
              kind: 2,
              slots: 2,
              priority: 0,
              dueDay: 0,
              place: gym,
              mode: transit,
            ),
          ),
        ],
        fixed,
        t,
      );
      final before = planTravel(first, t);
      final moved = [
        first.items.single.withPlaced(const [Chunk(36, 2)]),
      ];
      final second = schedule(
        items: [
          Item(
            id: 'gym',
            task: moved.single.task,
            placed: const [Chunk(36, 2)],
            pinned: true,
          ),
        ],
        fixed: fixed,
        chooser: const EarliestFitChooser(),
      );
      final after = planTravel(second, t);
      final d = diffTravel(before, after);
      expect(d.removed.map((b) => b.key), contains('event@14>gym'));
      expect(
        d.added.every((b) => b.chunk.end <= 36 || b.fromId == 'gym'),
        isTrue,
      );
      final same = diffTravel(before, before);
      expect(same.added, isEmpty);
      expect(same.removed, isEmpty);
    });
  });

  test('random weeks keep real travel gaps and produce feasible blocks', () {
    for (var seed = 0; seed < 25; seed++) {
      final rng = Random(seed);
      final fixed = randomEvents(rng);
      final items = randomItems(rng);
      final t = TravelTimes(
        minutes: {
          const TravelKey(home, office, transit): 40,
          const TravelKey(office, home, transit): 40,
          const TravelKey(office, gym, transit): 50,
          const TravelKey(gym, office, transit): 50,
          const TravelKey(home, other, transit): 75,
          const TravelKey(other, home, transit): 75,
        },
      );
      final p = schedule(
        items: items,
        fixed: fixed,
        chooser: const EarliestFitChooser(),
        options: Options(travel: t),
      );
      final blocks = planTravel(p, t);
      final used = List.filled(nSlots, 0);
      for (var s = 0; s < nSlots; s++) {
        if (p.world.busy[s]) used[s]++;
      }
      for (final b in blocks.where((b) => !b.infeasible)) {
        for (var s = b.chunk.start; s < b.chunk.end; s++) {
          used[s]++;
        }
      }
      expect(
        used.every((n) => n <= 1),
        isTrue,
        reason: 'seed $seed: a travel block overlaps something',
      );
      for (final b in blocks) {
        final fromItem = b.fromId.startsWith('event@');
        final toItem = b.toId.startsWith('event@');
        if (!(fromItem && toItem)) {
          expect(
            b.infeasible,
            isFalse,
            reason: 'seed $seed: ${b.key} has no room for travel',
          );
        }
      }
    }
  });
}
