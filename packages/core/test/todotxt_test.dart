import 'dart:math';

import 'package:sequencer_core/sequencer_core.dart';
import 'package:test/test.dart';

void main() {
  group('standard todo.txt', () {
    test('priority, contexts and projects', () {
      final t = TodoTask.parse(
        '(B) Schedule Goodwill pickup +GarageSale @phone',
      );
      expect(t.priority, 'B');
      expect(t.text, 'Schedule Goodwill pickup');
      expect(t.projects, ['GarageSale']);
      expect(t.contexts, ['phone']);
      expect(t.done, isFalse);
    });

    test('creation date after the priority', () {
      final t = TodoTask.parse('(A) 2011-03-02 Call Mom');
      expect(t.priority, 'A');
      expect(t.created, const LocalDate(2011, 3, 2));
      expect(t.text, 'Call Mom');
    });

    test(
      'completed lines carry the completion date, then the creation date',
      () {
        final t = TodoTask.parse(
          "x 2011-03-02 2011-03-01 Review Tim's pull request +TodoTxtTouch @github",
        );
        expect(t.done, isTrue);
        expect(t.completed, const LocalDate(2011, 3, 2));
        expect(t.created, const LocalDate(2011, 3, 1));
        expect(t.priority, isNull);
        expect(
          TodoTask.parse('x 2011-03-03 Call Mom').completed,
          const LocalDate(2011, 3, 3),
        );
      },
    );

    test('things that look like a priority or completion but are not', () {
      expect(TodoTask.parse('(a) lowercase').priority, isNull);
      expect(
        TodoTask.parse('Really gotta call Mom (A) @phone').priority,
        isNull,
      );
      expect(TodoTask.parse('(A)no space').priority, isNull);
      expect(TodoTask.parse('xylophone lesson').done, isFalse);
      expect(TodoTask.parse('x').done, isFalse);
      expect(TodoTask.parse('x').text, 'x');
      expect(TodoTask.parse('2011-13-45 not a date').created, isNull);
    });

    test('a url or a time is text, not a tag', () {
      final t = TodoTask.parse(
        'Read http://example.com at 10:30 and mail@example.com',
      );
      expect(t.tokens.where((x) => x.kind == TokenKind.tag), isEmpty);
      expect(t.contexts, isEmpty);
    });

    test('files skip blank lines and tolerate CRLF', () {
      final tasks = TodoTask.parseFile('(A) one\r\n\r\n   \r\n(B) two\r\n');
      expect(tasks.map((t) => t.text), ['one', 'two']);
    });
  });

  group('extension tags', () {
    final t = TodoTask.parse(
      '(A) Write quarterly report +work @deep dur:1h30m due:2026-12-30 win:09:00-13:00 loc:office by:transit split:no own:seq id:7f3a',
    );

    test('are read into typed values', () {
      expect(t.durationMinutes, 90);
      expect(t.due, const LocalDate(2026, 12, 30));
      expect(t.window, (540, 780));
      expect(t.place, 'office');
      expect(t.mode, 1);
      expect(t.split, isFalse);
      expect(t.owned, isTrue);
      expect(t.id, '7f3a');
      expect(t.warnings, isEmpty);
    });

    test('durations', () {
      expect(parseDuration('90m'), 90);
      expect(parseDuration('2h'), 120);
      expect(parseDuration('1.5h'), 90);
      expect(parseDuration('1h30m'), 90);
      for (final bad in ['', '0m', '90', 'h', '2x', '-5m', '1h1h', 'm30']) {
        expect(parseDuration(bad), isNull, reason: bad);
      }
    });

    test('windows', () {
      expect(parseWindow('09:00-13:00'), (540, 780));
      expect(parseWindow('7:30-8:00'), (450, 480));
      expect(parseWindow('22:00-24:00'), (1320, 1440));
      for (final bad in [
        '13:00-09:00',
        '09:00-09:00',
        '25:00-26:00',
        '09:60-10:00',
        '9-13',
        '09:00',
      ]) {
        expect(parseWindow(bad), isNull, reason: bad);
      }
    });

    test('a quoted place keeps its spaces', () {
      final q = TodoTask.parse('Dentist loc:"12 Elm St, Leeds" dur:1h');
      expect(q.place, '12 Elm St, Leeds');
      expect(q.durationMinutes, 60);
      expect(q.toLine(), 'Dentist loc:"12 Elm St, Leeds" dur:1h');
    });

    test('bad values become warnings and the task is still readable', () {
      final b = TodoTask.parse(
        'Pay rent dur:soon due:2026-02-30 win:late by:rocket split:maybe own:me loc:"" ',
      );
      expect(b.durationMinutes, isNull);
      expect(b.due, isNull);
      expect(b.window, isNull);
      expect(b.mode, isNull);
      expect(b.split, isNull);
      expect(
        b.warnings.map((w) => w.token.split(':').first),
        containsAll(['dur', 'due', 'win', 'by', 'split', 'own']),
      );
      expect(b.text, 'Pay rent');
    });

    test('the first duplicate wins and the rest are reported', () {
      final d = TodoTask.parse('Task dur:30m dur:2h');
      expect(d.durationMinutes, 30);
      expect(d.warnings.single.message, contains('duplicate'));
    });

    test('an unterminated quote is reported, not fatal', () {
      final u = TodoTask.parse('Visit loc:"12 Elm St dur:1h');
      expect(u.warnings.map((w) => w.message), contains('unterminated quote'));
    });

    test('unknown tags survive untouched', () {
      final u = TodoTask.parse('(C) Thing t:2026-01-05 custom:value rec:+1w');
      expect(u.tag('t'), '2026-01-05');
      expect(u.toLine(), '(C) Thing t:2026-01-05 custom:value rec:+1w');
      expect(u.warnings, isEmpty);
    });
  });

  group('round trips', () {
    test('a normalised line comes back exactly', () {
      const lines = [
        '(A) 2026-12-21 Write report +work @deep dur:6h due:2026-12-30 win:09:00-13:00 own:seq id:ab12',
        'x 2026-12-22 2026-12-21 Gym @health dur:1h pri:B',
        'Buy milk',
        '(Z) loc:"1 A Street" by:walk',
      ];
      for (final l in lines) {
        expect(TodoTask.parse(l).toLine(), l);
      }
    });

    test('extra spaces collapse to one', () {
      expect(
        TodoTask.parse('  (A)   Call   Mom   @phone  ').toLine(),
        '(A) Call Mom @phone',
      );
    });

    test('parse, write, parse is stable on random lines', () {
      final rng = Random(1);
      const words = [
        '(A)',
        '(b)',
        'x',
        '2026-12-30',
        '2026-02-31',
        '+work',
        '@deep',
        'dur:2h',
        'dur:x',
        'due:2026-01-02',
        'win:09:00-10:00',
        'loc:"a b"',
        'loc:gym',
        'by:walk',
        'own:seq',
        'id:1',
        'http://a.b',
        '10:30',
        'hello',
        'wörld',
        '"',
        'k:"v',
        '+',
        '@',
        ':',
        'a:b:c',
        'dur:',
      ];
      for (var n = 0; n < 2000; n++) {
        final line = [
          for (var i = rng.nextInt(9); i > 0; i--)
            words[rng.nextInt(words.length)],
        ].join(rng.nextBool() ? ' ' : '  ');
        final once = TodoTask.parse(line);
        final twice = TodoTask.parse(once.toLine());
        expect(twice.toLine(), once.toLine(), reason: 'line: "$line"');
        expect(twice.done, once.done, reason: 'line: "$line"');
        expect(twice.priority, once.priority, reason: 'line: "$line"');
      }
    });

    test('arbitrary text never throws', () {
      final rng = Random(2);
      for (var n = 0; n < 3000; n++) {
        final s = String.fromCharCodes([
          for (var i = rng.nextInt(60); i > 0; i--) rng.nextInt(0x2fff),
        ]);
        final t = TodoTask.parse(s);
        t.warnings;
        t.durationMinutes;
        t.window;
        t.due;
        t.toLine();
      }
      expect(TodoTask.parse('').toLine(), '');
      expect(TodoTask.parse('   \t ').tokens, isEmpty);
    });
  });

  group('editing', () {
    test('withTag replaces in place or appends', () {
      final t = TodoTask.parse('Task own:other dur:1h @a');
      expect(t.withTag('own', 'seq').toLine(), 'Task own:seq dur:1h @a');
      expect(t.withTag('id', 'x1').toLine(), 'Task own:other dur:1h @a id:x1');
    });

    test('withTag quotes values with spaces and strips quote characters', () {
      expect(
        TodoTask.parse('T').withTag('loc', '12 Elm St').toLine(),
        'T loc:"12 Elm St"',
      );
      expect(TodoTask.parse('T').withTag('loc', 'say "hi"').place, "say 'hi'");
      expect(
        TodoTask.parse('T').withTag('loc', '12 Elm St').place,
        '12 Elm St',
      );
    });

    test('withoutTag removes every copy', () {
      expect(TodoTask.parse('T id:1 x id:2').withoutTag('id').toLine(), 'T x');
    });

    test('priority can be set and cleared', () {
      final t = TodoTask.parse('(B) T');
      expect(t.withPriority('A').toLine(), '(A) T');
      expect(t.withPriority(null).toLine(), 'T');
      expect(t.withPriority('a').toLine(), '(B) T');
    });

    test('complete keeps the priority in pri: and reopen restores it', () {
      final t = TodoTask.parse('(A) 2026-12-01 Call Mom @phone');
      final done = t.complete(const LocalDate(2026, 12, 23));
      expect(done.toLine(), 'x 2026-12-23 2026-12-01 Call Mom @phone pri:A');
      final back = done.reopen();
      expect(back.toLine(), '(A) 2026-12-01 Call Mom @phone');
      expect(back.done, isFalse);
    });
  });

  group('dates', () {
    test('real calendar dates only', () {
      expect(LocalDate.tryParse('2028-02-29'), isNotNull);
      expect(LocalDate.tryParse('2027-02-29'), isNull);
      expect(LocalDate.tryParse('2026-12-3'), isNull);
      expect(LocalDate.tryParse('26-12-03'), isNull);
    });

    test('arithmetic', () {
      const a = LocalDate(2026, 12, 28);
      expect(a.addDays(5).toString(), '2027-01-02');
      expect(const LocalDate(2026, 12, 30).daysSince(a), 2);
      expect(a.addDays(-1).compareTo(a), lessThan(0));
    });
  });

  group('mapping to a schedulable task', () {
    final config = MappingConfig(
      weekStart: const LocalDate(2026, 12, 21),
      kindOfContext: const {'deep': 0, 'admin': 1, 'health': 2, 'errand': 3},
      placeByName: const {'home': 0, 'office': 1, 'gym': 2},
      placeOfContext: const {'work': 1, 'health': 2},
    );

    test('a full line', () {
      final m = toTask(
        TodoTask.parse(
          '(A) Report @deep dur:6h due:2026-12-30 win:09:00-13:00 loc:office by:drive',
        ),
        config,
      );
      final t = m.task!;
      expect(t.kind, 0);
      expect(t.slots, 15);
      expect(t.priority, 0);
      expect(t.dueDay, 6);
      expect(t.window, (18, 26));
      expect(t.place, 1);
      expect(t.mode, 0);
      expect(m.problems, isEmpty);
    });

    test('durations round up to whole 25 minute slots', () {
      int slots(String d) =>
          toTask(TodoTask.parse('T dur:$d'), config).task!.slots;
      expect(slots('25m'), 1);
      expect(slots('26m'), 2);
      expect(slots('1h'), 3);
      expect(slots('5m'), 1);
    });

    test('place comes from loc:, else the context, else the default', () {
      expect(toTask(TodoTask.parse('T dur:1h loc:gym'), config).task!.place, 2);
      expect(toTask(TodoTask.parse('T dur:1h @work'), config).task!.place, 1);
      expect(toTask(TodoTask.parse('T dur:1h'), config).task!.place, 0);
      final unknown = toTask(
        TodoTask.parse('T dur:1h loc:"12 Elm St"'),
        config,
      );
      expect(unknown.task!.place, 0);
      expect(unknown.problems.single, contains('geocoding'));
    });

    test('due day is clamped to the planning week', () {
      int day(String due) =>
          toTask(TodoTask.parse('T dur:1h due:$due'), config).task!.dueDay;
      expect(day('2026-12-20'), 0);
      expect(day('2026-12-23'), 2);
      expect(day('2027-03-01'), 6);
      expect(toTask(TodoTask.parse('T dur:1h'), config).task!.dueDay, 6);
    });

    test('lines that cannot be scheduled say why', () {
      expect(toTask(TodoTask.parse('No duration'), config).task, isNull);
      expect(
        toTask(TodoTask.parse('T dur:soon'), config).problems.single,
        contains('not a valid'),
      );
      expect(
        toTask(TodoTask.parse('x 2026-12-01 T dur:1h'), config).task,
        isNull,
      );
    });

    test('priorities map to levels', () {
      int p(String line) =>
          toTask(TodoTask.parse('$line dur:1h'), config).task!.priority;
      expect(
        [p('(A) T'), p('(B) T'), p('(C) T'), p('(M) T'), p('T')],
        [0, 1, 2, 2, 2],
      );
    });
  });
}
