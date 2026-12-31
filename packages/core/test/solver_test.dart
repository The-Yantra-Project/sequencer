import 'dart:math';

import 'package:sequencer_core/sequencer_core.dart';
import 'package:test/test.dart';

import 'solver_helpers.dart';

void checkInvariants(Proposal p, World fixed, Options options) {
  final count = List.filled(nSlots, 0);
  for (var s = 0; s < nSlots; s++) {
    if (fixed.busy[s]) count[s]++;
  }
  final late = {
    for (final w in p.warnings)
      if (w.kind == WarningKind.late) w.itemId,
  };
  for (var i = 0; i < p.items.length; i++) {
    final item = p.items[i];
    if (item.placed.isEmpty) continue;
    expect(
      item.placed.fold<int>(0, (a, c) => a + c.slots),
      item.task.slots,
      reason: '${item.id} total slots',
    );
    final perDay = <int, int>{};
    for (var k = 0; k < item.placed.length; k++) {
      final c = item.placed[k];
      for (var s = c.start; s < c.end; s++) {
        count[s]++;
      }
      perDay[c.start ~/ slotsPerDay] =
          (perDay[c.start ~/ slotsPerDay] ?? 0) + 1;
      if (k > 0) {
        expect(
          c.start,
          greaterThanOrEqualTo(item.placed[k - 1].end),
          reason: '${item.id} chunk order',
        );
      }
      if (!late.contains(item.id)) {
        expect(
          c.start ~/ slotsPerDay,
          lessThanOrEqualTo(item.task.dueDay),
          reason: '${item.id} due day',
        );
      }
      final alone = p.world.copy()..clear(c.start, c.slots);
      final valid = candidateStarts(
        item.task.copyWith(slots: c.slots, dueDay: nDays - 1),
        alone,
        times: options.travel,
        rules: options.rules,
      );
      expect(
        valid,
        contains(c.start),
        reason: '${item.id} chunk $c breaks a hard rule',
      );
    }
    for (final n in perDay.values) {
      expect(n, lessThanOrEqualTo(options.maxChunksPerDay));
    }
    final a = item.task.after;
    if (a >= 0 && p.items[a].placed.isNotEmpty) {
      expect(
        item.placed.first.start,
        greaterThanOrEqualTo(p.items[a].placed.last.end),
        reason: '${item.id} before its prerequisite',
      );
    }
  }
  expect(count.every((n) => n <= 1), isTrue, reason: 'overlap');
}

void main() {
  final choosers = <String, SlotChooser>{
    'algorithm': const EarliestFitChooser(),
  };

  group('invariants hold on random weeks', () {
    for (final name in ['algorithm', 'model']) {
      test(name, () {
        for (var seed = 0; seed < 25; seed++) {
          final rng = Random(seed);
          final fixed = randomEvents(rng);
          final items = randomItems(rng);
          const options = Options();
          final chooser = name == 'model'
              ? ModelChooser(_scorer(), threshold: 0.0)
              : choosers['algorithm']!;
          final proposal = schedule(
            items: items,
            fixed: fixed,
            chooser: chooser,
            options: options,
          );
          checkInvariants(proposal, fixed, options);
        }
      });
    }
  });

  test('same input gives the same plan', () {
    final a = schedule(
      items: randomItems(Random(3)),
      fixed: randomEvents(Random(3)),
      chooser: const EarliestFitChooser(),
    );
    final b = schedule(
      items: randomItems(Random(3)),
      fixed: randomEvents(Random(3)),
      chooser: const EarliestFitChooser(),
    );
    expect(
      [for (final i in a.items) i.placed],
      [for (final i in b.items) i.placed],
    );
  });

  test('planning an already planned week changes nothing', () {
    final fixed = randomEvents(Random(4));
    final first = schedule(
      items: randomItems(Random(4)),
      fixed: fixed,
      chooser: const EarliestFitChooser(),
    );
    final second = schedule(
      items: first.items,
      fixed: fixed,
      chooser: const EarliestFitChooser(),
    );
    expect(
      second.changes.every(
        (c) => c.kind == ChangeKind.unchanged || c.kind == ChangeKind.pushed,
      ),
      isTrue,
    );
    expect(
      [for (final i in second.items) i.placed],
      [for (final i in first.items) i.placed],
    );
  });

  test('a long task is split over days within the daily chunk limit', () {
    final fixed = World();
    for (var d = 0; d < nDays; d++) {
      fixed.occupy(d * slotsPerDay + 20, 18, meeting, 0);
    }
    final items = [
      const Item(
        id: 'report',
        task: Task(kind: 0, slots: 20, priority: 0, dueDay: 5),
      ),
    ];
    final p = schedule(
      items: items,
      fixed: fixed,
      chooser: const EarliestFitChooser(),
    );
    final chunks = p.items.single.placed;
    expect(chunks.length, greaterThan(1));
    expect(chunks.fold<int>(0, (a, c) => a + c.slots), 20);
    expect(p.changes.single.kind, ChangeKind.split);
    checkInvariants(p, fixed, const Options());
  });

  group('priorities', () {
    test('a high priority task evicts lower priority ones, never higher', () {
      final fixed = World();
      final lows = [
        for (var j = 0; j < 12; j++)
          Item(
            id: 'low$j',
            task: const Task(
              kind: 1,
              slots: 2,
              priority: 2,
              dueDay: 0,
              place: 0,
            ),
          ),
      ];
      final first = schedule(
        items: lows,
        fixed: fixed,
        chooser: const EarliestFitChooser(),
      );
      expect(first.items.every((i) => i.placed.isNotEmpty), isTrue);
      final mids = [
        for (var j = 0; j < 4; j++)
          Item(
            id: 'mid$j',
            task: const Task(
              kind: 1,
              slots: 2,
              priority: 1,
              dueDay: 6,
              place: 0,
            ),
          ),
      ];
      final withMids = schedule(
        items: [...first.items, ...mids],
        fixed: fixed,
        chooser: const EarliestFitChooser(),
      );
      final urgent = const Item(
        id: 'urgent',
        task: Task(kind: 1, slots: 4, priority: 0, dueDay: 0, place: 0),
      );
      final p = schedule(
        items: [...withMids.items, urgent],
        fixed: fixed,
        chooser: const EarliestFitChooser(),
      );
      expect(p.items.last.placed, isNotEmpty);
      expect(
        p.items.last.placed.every((c) => c.start ~/ slotsPerDay == 0),
        isTrue,
      );
      for (final item in p.items.where((i) => i.id.startsWith('mid'))) {
        expect(
          item.placed,
          isNotEmpty,
          reason: '${item.id} must not be evicted for a lower priority reason',
        );
      }
      checkInvariants(p, fixed, const Options());
    });

    test('a task that cannot meet its due day is raised and flagged', () {
      final fixed = World()..occupy(14, 28, meeting, 1);
      final blocker = Item(
        id: 'blocker',
        task: const Task(kind: 1, slots: 2, priority: 1, dueDay: 3, place: 1),
        placed: const [Chunk(42, 2)],
      );
      final needy = const Item(
        id: 'needy',
        task: Task(kind: 1, slots: 2, priority: 2, dueDay: 0, place: 1),
      );
      final p = schedule(
        items: [blocker, needy],
        fixed: fixed,
        chooser: const EarliestFitChooser(),
      );
      expect(p.items[1].placed.single.start, 42);
      expect(
        p.warnings.where(
          (w) => w.kind == WarningKind.dueBumped && w.itemId == 'needy',
        ),
        isNotEmpty,
      );
      expect(p.items[0].placed, isNotEmpty);
      expect(p.items[0].placed.single.start, isNot(42));
      expect(p.changes[0].kind, ChangeKind.moved);
    });

    test('pinned items are never moved', () {
      final fixed = World()..occupy(14, 28, meeting, 1);
      final pinned = Item(
        id: 'pinned',
        task: const Task(kind: 1, slots: 2, priority: 2, dueDay: 3, place: 1),
        placed: const [Chunk(42, 2)],
        pinned: true,
      );
      final needy = const Item(
        id: 'needy',
        task: Task(kind: 1, slots: 2, priority: 0, dueDay: 0, place: 1),
      );
      final p = schedule(
        items: [pinned, needy],
        fixed: fixed,
        chooser: const EarliestFitChooser(),
      );
      expect(p.items[0].placed, [const Chunk(42, 2)]);
      expect(p.items[1].placed, isNotEmpty);
      expect(p.items[1].placed.first.start ~/ slotsPerDay, greaterThan(0));
      expect(p.warnings.map((w) => w.kind), contains(WarningKind.late));
    });
  });

  test('a task whose slot is now taken by a fixed event is moved, unless it is pinned', () {
    final fixed = World()..occupy(20, 4, meeting, 0);
    final clash = Item(
      id: 'a',
      task: const Task(kind: 1, slots: 2, priority: 1, dueDay: 0),
      placed: const [Chunk(21, 2)],
    );
    final p = schedule(
      items: [clash],
      fixed: fixed,
      chooser: const EarliestFitChooser(),
    );
    expect(p.changes.single.kind, ChangeKind.moved);
    expect(p.changes.single.reason, contains('calendar event'));
    expect(p.items.single.placed.single.start, isNot(21));
    checkInvariants(p, fixed, const Options());

    final pinned = Item(
      id: 'a',
      task: clash.task,
      placed: const [Chunk(21, 2)],
      pinned: true,
    );
    final q = schedule(
      items: [pinned],
      fixed: fixed,
      chooser: const EarliestFitChooser(),
    );
    expect(q.changes.single.kind, ChangeKind.unchanged);
  });

  group('recorded choices', () {
    void expectMatches(Proposal p) {
      for (final item in p.items) {
        final events = p.choices[item.id];
        final change = p.changes.firstWhere((c) => c.itemId == item.id);
        if (change.kind == ChangeKind.unchanged || item.placed.isEmpty) {
          expect(events, isNull, reason: '${item.id} was not chosen');
          continue;
        }
        expect(events, isNotNull, reason: item.id);
        expect(
          {for (final e in events!) e.chunk},
          item.placed.toSet(),
          reason: '${item.id} chunks',
        );
        for (final e in events) {
          expect(e.rows.length, e.starts.length);
          expect(e.rows.first.length, featureNames.length);
          expect(e.starts[e.chosen], e.chunk.start);
        }
      }
    }

    test('are kept only when asked, and only for what was newly placed', () {
      for (var seed = 0; seed < 10; seed++) {
        final fixed = randomEvents(Random(seed));
        final items = randomItems(Random(seed));
        final plain = schedule(
          items: items,
          fixed: fixed,
          chooser: const EarliestFitChooser(),
        );
        expect(plain.choices, isEmpty);
        final p = schedule(
          items: items,
          fixed: fixed,
          chooser: const EarliestFitChooser(),
          options: const Options(recordChoices: true),
        );
        expect(
          [for (final i in p.items) i.placed],
          [for (final i in plain.items) i.placed],
          reason: 'recording changes nothing',
        );
        expectMatches(p);
      }
    });

    test(
      'describe the final placement after evictions, not abandoned attempts',
      () {
        final fixed = World();
        final lows = [
          for (var j = 0; j < 14; j++)
            Item(
              id: 'low$j',
              task: const Task(
                kind: 1,
                slots: 2,
                priority: 2,
                dueDay: 0,
                place: 0,
              ),
            ),
        ];
        final first = schedule(
          items: lows,
          fixed: fixed,
          chooser: const EarliestFitChooser(),
        );
        final urgent = const Item(
          id: 'urgent',
          task: Task(kind: 1, slots: 4, priority: 0, dueDay: 0, place: 0),
        );
        final p = schedule(
          items: [...first.items, urgent],
          fixed: fixed,
          chooser: const EarliestFitChooser(),
          options: const Options(recordChoices: true),
        );
        expectMatches(p);
        expect(p.choices.containsKey('urgent'), isTrue);
        final moved = p.changes
            .where((c) => c.kind == ChangeKind.moved)
            .map((c) => c.itemId);
        expect(moved, isNotEmpty);
        for (final id in moved) {
          expect(p.choices[id], hasLength(1));
        }
      },
    );

    test('carry the scorer confidence and the fallback flag', () {
      final scorer = _scorer();
      final items = [
        const Item(
          id: 'x',
          task: Task(kind: 1, slots: 2, priority: 1, dueDay: 4, place: 1),
        ),
      ];
      final p = schedule(
        items: items,
        fixed: World(),
        chooser: ModelChooser(scorer, threshold: 1.1),
        options: const Options(recordChoices: true),
      );
      final e = p.choices['x']!.single;
      expect(e.fellBack, isTrue);
      expect(e.confidence, isNotNull);
      expect(e.chosen, 0);
    });
  });

  test('a missed task is placed again after the miss', () {
    final missed = Item(
      id: 'gym',
      task: const Task(kind: 2, slots: 2, priority: 1, dueDay: 6, place: 2),
      origin: 16,
    );
    final p = schedule(
      items: [missed],
      fixed: World(),
      chooser: const EarliestFitChooser(),
      options: const Options(now: slotsPerDay),
    );
    expect(
      p.items.single.placed.single.start,
      greaterThanOrEqualTo(slotsPerDay),
    );
    expect(p.changes.single.reason, contains('Missed'));
  });

  test('a dependent task starts after its prerequisite ends', () {
    final items = [
      const Item(
        id: 'draft',
        task: Task(kind: 0, slots: 4, priority: 1, dueDay: 6),
      ),
      const Item(
        id: 'review',
        task: Task(kind: 0, slots: 2, priority: 0, dueDay: 6, after: 0),
      ),
    ];
    final p = schedule(
      items: items,
      fixed: World(),
      chooser: const EarliestFitChooser(),
    );
    expect(
      p.items[1].placed.first.start,
      greaterThanOrEqualTo(p.items[0].placed.last.end),
    );
  });

  test(
    'a prerequisite is never evicted by a task less urgent than its dependent',
    () {
      final fixed = World()..occupy(14, 28, meeting, 1);
      final items = [
        const Item(
          id: 'prep',
          task: Task(kind: 1, slots: 2, priority: 2, dueDay: 6, place: 1),
          placed: [Chunk(42, 2)],
        ),
        const Item(
          id: 'main',
          task: Task(
            kind: 1,
            slots: 2,
            priority: 0,
            dueDay: 6,
            place: 1,
            after: 0,
          ),
          placed: [Chunk(94, 2)],
        ),
        const Item(
          id: 'mid',
          task: Task(kind: 1, slots: 2, priority: 1, dueDay: 0, place: 1),
        ),
      ];
      final p = schedule(
        items: items,
        fixed: fixed,
        chooser: const EarliestFitChooser(),
      );
      expect(p.items[0].placed, [const Chunk(42, 2)]);
      expect(p.items[1].placed, [const Chunk(94, 2)]);
      expect(p.items[2].placed.first.start ~/ slotsPerDay, greaterThan(0));
    },
  );

  test('the model chooser falls back to the earliest slot when unsure', () {
    final scorer = _scorer();
    final items = [
      const Item(
        id: 'x',
        task: Task(kind: 1, slots: 2, priority: 1, dueDay: 4, place: 1),
      ),
    ];
    final unsure = schedule(
      items: items,
      fixed: World(),
      chooser: ModelChooser(scorer, threshold: 1.1),
    );
    final earliest = schedule(
      items: items,
      fixed: World(),
      chooser: const EarliestFitChooser(),
    );
    expect(unsure.items.single.placed, earliest.items.single.placed);
    expect(
      unsure.warnings.map((w) => w.kind),
      contains(WarningKind.lowConfidence),
    );
  });
}

LinearScorer _scorer() {
  final n = featureNames.length;
  final w = List.filled(n, 0.0);
  w[featureNames.indexOf('lunch_overlap')] = -1.0;
  w[featureNames.indexOf('earliness')] = -0.5;
  return LinearScorer(
    weights: w,
    mean: List.filled(n, 0.0),
    std: List.filled(n, 1.0),
  );
}
