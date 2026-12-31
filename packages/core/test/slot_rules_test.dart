import 'dart:math';

import 'package:sequencer_core/sequencer_core.dart';
import 'package:test/test.dart';

import 'solver_helpers.dart';

SlotRules rulesOf(List<TimeSlot> slots, {int firstWeekday = 1}) =>
    SlotRules(compileSlots(slots), firstWeekday: firstWeekday);

const sleepHard = TimeSlot(
  name: 'Sleep',
  startMin: 23 * 60,
  endMin: 7 * 60,
  days: {1, 2, 3, 4, 5, 6, 7},
  rule: SlotRule.blocked,
  severity: Severity.hard,
);

TimeSlot lunch(Severity s) => TimeSlot(
  name: 'Lunch',
  startMin: 12 * 60,
  endMin: 13 * 60,
  days: const {1, 2, 3, 4, 5, 6, 7},
  rule: SlotRule.blocked,
  severity: s,
);

TimeSlot office(Severity s) => TimeSlot(
  name: 'Office hours',
  startMin: 9 * 60,
  endMin: 17 * 60,
  days: const {1, 2, 3, 4, 5},
  rule: SlotRule.context,
  contexts: const ['work'],
  severity: s,
);

int slotAt(int day, int hour, [int minute = 0]) =>
    day * slotsPerDay + (hour * 60 + minute) ~/ 30;

Proposal plan(
  List<Item> items,
  World fixed,
  SlotRules rules, {
  SlotChooser chooser = const EarliestFitChooser(),
}) => schedule(
  items: items,
  fixed: fixed,
  chooser: chooser,
  options: Options(rules: rules),
);

void main() {
  group('hard rules in candidate generation', () {
    const task = Task(kind: 1, slots: 2, priority: 0, dueDay: 0);
    final rules = rulesOf([sleepHard]);

    test('nothing starts or runs into a hard block', () {
      final starts = candidateStarts(task, World(), rules: rules);
      expect(starts.first, slotAt(0, 7));
      expect(starts.last, slotAt(0, 22));
      for (final s in starts) {
        for (var c = s; c < s + 2; c++) {
          expect(rules.cell(c).isHardBlocked, isFalse, reason: 'start $s');
        }
      }
    });

    test(
      'the day now runs to 23:00, an hour later than the legacy waking hours',
      () {
        expect(candidateStarts(task, World()).last, slotAt(0, 21));
        expect(
          candidateStarts(task, World(), rules: rules).last,
          slotAt(0, 22),
        );
      },
    );

    test('a task never crosses midnight, even with no rules at all', () {
      final free = rulesOf(const []);
      final starts = candidateStarts(task, World(), rules: free);
      expect(starts.first, 0);
      expect(starts.last, slotAt(0, 23));
      expect(starts, isNot(contains(slotAt(0, 23, 30))));
    });

    test('rules follow the weekday the planning week starts on', () {
      const saturday = TimeSlot(
        name: 'Sat',
        startMin: 0,
        endMin: 24 * 60 - 1,
        days: {6},
        rule: SlotRule.blocked,
        severity: Severity.hard,
      );
      final monday = rulesOf(const [saturday], firstWeekday: 1);
      final wednesday = rulesOf(const [saturday], firstWeekday: 3);
      expect(monday.cell(slotAt(5, 10)).isHardBlocked, isTrue);
      expect(monday.cell(slotAt(3, 10)).isHardBlocked, isFalse);
      expect(wednesday.cell(slotAt(3, 10)).isHardBlocked, isTrue);
      expect(wednesday.cell(slotAt(5, 10)).isHardBlocked, isFalse);
      const wide = Task(kind: 1, slots: 2, priority: 0, dueDay: 6);
      expect(
        candidateStarts(
          wide,
          World(),
          rules: wednesday,
        ).where((s) => s ~/ slotsPerDay == 3),
        isEmpty,
      );
    });

    test('a hard context slot only takes matching tasks', () {
      final r = rulesOf([office(Severity.hard)]);
      const other = Task(kind: 1, slots: 2, priority: 0, dueDay: 0);
      const work = Task(
        kind: 1,
        slots: 2,
        priority: 0,
        dueDay: 0,
        contexts: ['work'],
      );
      expect(
        candidateStarts(
          other,
          World(),
          rules: r,
        ).where((s) => s >= slotAt(0, 9) && s < slotAt(0, 17)),
        isEmpty,
      );
      expect(candidateStarts(work, World(), rules: r), contains(slotAt(0, 10)));
    });
  });

  group('soft rules are avoided, then broken with a warning', () {
    World dayFilledExcept(int fromHour, int toHour) {
      final w = World();
      for (var c = slotAt(0, 7); c < slotAt(0, 23); c++) {
        if (c < slotAt(0, fromHour) || c >= slotAt(0, toHour)) {
          w.occupy(c, 1, meeting, 0);
        }
      }
      return w;
    }

    test('a soft block is avoided when there is room elsewhere', () {
      final fixed = World()
        ..occupy(slotAt(0, 7), slotAt(0, 12) - slotAt(0, 7), meeting, 0);
      final p = plan(
        [
          const Item(
            id: 't',
            task: Task(kind: 1, slots: 2, priority: 0, dueDay: 0),
          ),
        ],
        fixed,
        rulesOf([sleepHard, lunch(Severity.soft)]),
      );
      expect(p.items.single.placed.single.start, slotAt(0, 13));
      expect(p.warnings.where((w) => w.kind == WarningKind.slotRule), isEmpty);
    });

    test('a soft block is used, with a warning, when nothing else fits', () {
      final p = plan(
        [
          const Item(
            id: 't',
            task: Task(kind: 1, slots: 2, priority: 0, dueDay: 0),
          ),
        ],
        dayFilledExcept(12, 13),
        rulesOf([sleepHard, lunch(Severity.soft)]),
      );
      expect(p.items.single.placed.single.start, slotAt(0, 12));
      final w = p.warnings.singleWhere((w) => w.kind == WarningKind.slotRule);
      expect(w.itemId, 't');
      expect(w.message, contains('Lunch'));
    });

    test(
      'a hard block is never used, so the task goes late or stays unscheduled',
      () {
        final p = plan(
          [
            const Item(
              id: 't',
              task: Task(kind: 1, slots: 2, priority: 0, dueDay: 0),
            ),
          ],
          dayFilledExcept(12, 13),
          rulesOf([sleepHard, lunch(Severity.hard)]),
        );
        final placed = p.items.single.placed;
        expect(placed.every((c) => c.start ~/ slotsPerDay > 0), isTrue);
        expect(p.warnings.map((w) => w.kind), contains(WarningKind.late));
      },
    );

    test('tasks stay out of office hours unless they match, and say so when forced in', () {
      final fixed = World()
        ..occupy(slotAt(0, 7), slotAt(0, 9) - slotAt(0, 7), meeting, 0);
      final rules = rulesOf([sleepHard, office(Severity.soft)]);
      final p = plan(
        [
          const Item(
            id: 'chore',
            task: Task(kind: 1, slots: 2, priority: 1, dueDay: 0),
          ),
          const Item(
            id: 'report',
            task: Task(
              kind: 1,
              slots: 2,
              priority: 0,
              dueDay: 0,
              contexts: ['work'],
            ),
          ),
        ],
        fixed,
        rules,
      );
      expect(p.items[1].placed.single.start, slotAt(0, 9));
      expect(p.items[0].placed.single.start, slotAt(0, 17));
      expect(p.warnings.where((w) => w.kind == WarningKind.slotRule), isEmpty);

      final tight = World();
      for (var c = slotAt(0, 7); c < slotAt(0, 23); c++) {
        if (c < slotAt(0, 9) || c >= slotAt(0, 17)) {
          tight.occupy(c, 1, meeting, 0);
        }
      }
      final forced = plan(
        [
          const Item(
            id: 'chore',
            task: Task(kind: 1, slots: 2, priority: 1, dueDay: 0),
          ),
        ],
        tight,
        rules,
      );
      expect(forced.items.single.placed.single.start, slotAt(0, 9));
      expect(
        forced.warnings
            .singleWhere((w) => w.kind == WarningKind.slotRule)
            .message,
        contains('Office hours'),
      );
    });

    test('a split task keeps each chunk out of a soft block where it can', () {
      final fixed = World();
      for (var d = 0; d < 7; d++) {
        fixed.occupy(slotAt(d, 7), slotAt(d, 11) - slotAt(d, 7), meeting, 0);
        fixed.occupy(slotAt(d, 14), slotAt(d, 23) - slotAt(d, 14), meeting, 0);
      }
      final p = plan(
        [
          const Item(
            id: 'long',
            task: Task(kind: 0, slots: 8, priority: 0, dueDay: 6),
          ),
        ],
        fixed,
        rulesOf([sleepHard, lunch(Severity.soft)]),
      );
      final chunks = p.items.single.placed;
      expect(chunks.fold<int>(0, (a, c) => a + c.slots), 8);
      for (final c in chunks) {
        final lunchCells = [
          for (var s = c.start; s < c.end; s++) s % slotsPerDay,
        ].where((s) => s >= 24 && s < 26);
        expect(lunchCells, isEmpty, reason: '$c overlaps lunch');
      }
    });
  });

  group('without rules nothing changes', () {
    test('a plan with no rules matches the old behaviour', () {
      for (var seed = 0; seed < 5; seed++) {
        final fixed = randomEvents(Random(seed));
        final items = randomItems(Random(seed));
        final a = schedule(
          items: items,
          fixed: fixed,
          chooser: const EarliestFitChooser(),
        );
        final b = schedule(
          items: items,
          fixed: fixed,
          chooser: const EarliestFitChooser(),
          options: const Options(),
        );
        expect(
          [for (final i in a.items) i.placed],
          [for (final i in b.items) i.placed],
        );
      }
    });
  });

  test('random weeks with the default rules never use a hard block', () {
    final rules = SlotRules(compileSlots(Settings.defaults().slots));
    for (final useModel in [false, true]) {
      for (var seed = 0; seed < 20; seed++) {
        final rng = Random(seed);
        final fixed = randomEvents(rng);
        final items = randomItems(rng);
        final n = featureNames.length;
        final scorer = LinearScorer(
          weights: List.filled(n, 0.0),
          mean: List.filled(n, 0.0),
          std: List.filled(n, 1.0),
        );
        final p = schedule(
          items: items,
          fixed: fixed,
          chooser: useModel ? ModelChooser(scorer) : const EarliestFitChooser(),
          options: Options(rules: rules),
        );
        final withViolations = <String>{};
        for (final item in p.items) {
          for (final c in item.placed) {
            for (var s = c.start; s < c.end; s++) {
              expect(
                rules.cell(s).isHardBlocked,
                isFalse,
                reason: 'seed $seed ${item.id} at $s',
              );
            }
            if (rules
                .softViolations(item.task.contexts, c.start, c.slots)
                .isNotEmpty) {
              withViolations.add(item.id);
            }
          }
        }
        final warned = {
          for (final w in p.warnings)
            if (w.kind == WarningKind.slotRule) w.itemId,
        };
        expect(
          warned,
          withViolations,
          reason:
              'seed $seed: every broken soft rule is reported, and only those',
        );
      }
    }
  });

  test('mapping a line keeps its contexts, lowercased', () {
    final m = toTask(
      TodoTask.parse('Report @Work @deep dur:1h'),
      const MappingConfig(weekStart: LocalDate(2026, 12, 21)),
    );
    expect(m.task!.contexts, ['work', 'deep']);
  });

  test('a week start date gives its weekday', () {
    expect(const LocalDate(2026, 12, 21).weekday, 1);
    expect(const LocalDate(2026, 12, 23).weekday, 3);
    expect(const LocalDate(2026, 12, 27).weekday, 7);
  });
}
