import 'dart:math';

import 'package:sequencer_core/sequencer_core.dart';
import 'package:test/test.dart';

String roundTrip(Settings s) =>
    settingsToToml(parseSettings(settingsToToml(s)).settings);

void main() {
  group('defaults and round trips', () {
    test('the defaults write and read back with no warnings', () {
      final text = settingsToToml(Settings.defaults());
      final r = parseSettings(text);
      expect(r.error, isNull);
      expect(r.warnings, isEmpty);
      expect(settingsToToml(r.settings), text);
    });

    test(
      'the defaults have sleep as a hard block and office hours as a context',
      () {
        final s = Settings.defaults();
        expect(s.slots.first.rule, SlotRule.blocked);
        expect(s.slots.first.severity, Severity.hard);
        expect(s.slots.last.contexts, ['work', 'admin']);
        expect(s.mode, SchedulerMode.decisionModel);
        expect(s.askOverMin, 90);
      },
    );

    test('every field survives a round trip', () {
      final s = Settings.defaults().copyWith(
        timeZone: 'Europe/London',
        weekStart: 'sunday',
        bufferMin: 10,
        maxChunksPerDay: 3,
        syncIntervalMin: 30,
        mode: SchedulerMode.algorithm,
        learn: false,
        switchBackOnRejection: false,
        rejectionLimit: 0.75,
        rejectionWindow: 20,
        retryModelAfterDays: 30,
        askFeedback: false,
        maxQuestionsPerWeek: 5,
        travelProvider: TravelProvider.osm,
        defaultTravelMode: 2,
        askOverMin: 120,
        osmRoutingUrl: 'https://router.example.org',
        osmGeocodingUrl: 'http://geo.example.org/search',
        calendarsRead: ['primary', 'work@example.com'],
        calendarWrite: 'planner@example.com',
        places: const [
          PlaceSetting(
            name: 'Home',
            address: '14 Elm Street, Leeds',
            contexts: ['home'],
          ),
          PlaceSetting(
            name: 'Gym',
            address: '8 "Park" Road',
            contexts: ['health', 'sport'],
          ),
        ],
        slots: const [
          TimeSlot(
            name: 'Night',
            startMin: 1380,
            endMin: 420,
            days: {1, 2, 3, 4, 5, 6, 7},
            rule: SlotRule.blocked,
            severity: Severity.hard,
          ),
          TimeSlot(
            name: 'Deep',
            startMin: 540,
            endMin: 690,
            days: {1, 3, 5},
            rule: SlotRule.context,
            contexts: ['deep'],
          ),
        ],
        contextKinds: const {'deep': 'deep', 'chores': 'errand'},
      );
      final text = settingsToToml(s);
      final r = parseSettings(text);
      expect(r.warnings, isEmpty);
      final b = r.settings;
      expect(b.timeZone, 'Europe/London');
      expect(b.weekStart, 'sunday');
      expect((b.bufferMin, b.maxChunksPerDay), (10, 3));
      expect(b.syncIntervalMin, 30);
      expect(b.mode, SchedulerMode.algorithm);
      expect(
        (b.learn, b.switchBackOnRejection, b.rejectionLimit, b.rejectionWindow),
        (false, false, 0.75, 20),
      );
      expect(
        (b.askFeedback, b.maxQuestionsPerWeek, b.retryModelAfterDays),
        (false, 5, 30),
      );
      expect(
        (b.travelProvider, b.defaultTravelMode, b.askOverMin),
        (TravelProvider.osm, 2, 120),
      );
      expect(
        (b.osmRoutingUrl, b.osmGeocodingUrl),
        ('https://router.example.org', 'http://geo.example.org/search'),
      );
      expect(b.calendarsRead, ['primary', 'work@example.com']);
      expect(b.calendarWrite, 'planner@example.com');
      expect(b.places.map((p) => p.address), [
        '14 Elm Street, Leeds',
        '8 "Park" Road',
      ]);
      expect(b.places.last.contexts, ['health', 'sport']);
      expect(b.slots.map((t) => t.days), [
        {1, 2, 3, 4, 5, 6, 7},
        {1, 3, 5},
      ]);
      expect(b.slots.first.severity, Severity.hard);
      expect(b.slots.last.contexts, ['deep']);
      expect(b.contextKinds, {'deep': 'deep', 'chores': 'errand'});
      expect(
        settingsToToml(b),
        settingsToToml(parseSettings(settingsToToml(b)).settings),
      );
    });

    test('lists can be emptied', () {
      final s = Settings.defaults().copyWith(
        slots: const [],
        places: const [],
        contextKinds: const {},
      );
      final b = parseSettings(settingsToToml(s)).settings;
      expect(b.slots, isEmpty);
      expect(b.places, isEmpty);
      expect(b.contextKinds, isEmpty);
    });

    test(
      'a file with only some sections fills in the rest without warnings',
      () {
        final r = parseSettings('[travel]\nprovider = "off"\n');
        expect(r.warnings, isEmpty);
        expect(r.settings.travelProvider, TravelProvider.off);
        expect(r.settings.slots.length, Settings.defaults().slots.length);
        expect(r.settings.maxChunksPerDay, 2);
        expect(parseSettings('').warnings, isEmpty);
      },
    );
  });

  group('bad input', () {
    test('invalid TOML returns the defaults and says why', () {
      final r = parseSettings('this is = = not toml [[');
      expect(r.error, isNotNull);
      expect(settingsToToml(r.settings), settingsToToml(Settings.defaults()));
    });

    test('arbitrary text never throws', () {
      final rng = Random(3);
      for (var n = 0; n < 1500; n++) {
        final s = String.fromCharCodes([
          for (var i = rng.nextInt(80); i > 0; i--) 32 + rng.nextInt(95),
        ]);
        final r = parseSettings(s);
        settingsToToml(r.settings);
      }
    });

    test('each bad value is reported by path and replaced by its default', () {
      final r = parseSettings('''
version = 1
[time]
time_zone = "not a zone!"
week_start = "friday"
[scheduling]
buffer_min = -5
max_chunks_per_day = "two"
[scheduler]
mode = "magic"
learn = "yes"
rejection_limit = 5
rejection_window = 1
ask_feedback = "sometimes"
retry_model_after_days = -3
max_questions_per_week = 99
[calendars]
sync_interval_min = 5000
[travel]
provider = "bing"
default_mode = "rocket"
ask_over_min = 5
osm_routing_url = "ftp://x"
osm_geocoding_url = "not a url"
''');
      final paths = r.warnings.map((w) => w.path).toSet();
      expect(
        paths,
        containsAll([
          'time.time_zone',
          'time.week_start',
          'scheduling.buffer_min',
          'scheduling.max_chunks_per_day',
          'scheduler.mode',
          'scheduler.learn',
          'scheduler.rejection_limit',
          'scheduler.rejection_window',
          'scheduler.ask_feedback',
          'scheduler.retry_model_after_days',
          'scheduler.max_questions_per_week',
          'calendars.sync_interval_min',
          'travel.provider',
          'travel.default_mode',
          'travel.ask_over_min',
          'travel.osm_routing_url',
          'travel.osm_geocoding_url',
        ]),
      );
      final s = r.settings;
      final d = Settings.defaults();
      expect(s.timeZone, 'device');
      expect(s.weekStart, 'monday');
      expect(s.bufferMin, d.bufferMin);
      expect(s.maxChunksPerDay, d.maxChunksPerDay);
      expect(s.syncIntervalMin, d.syncIntervalMin);
      expect(s.mode, d.mode);
      expect(s.learn, d.learn);
      expect(s.rejectionLimit, d.rejectionLimit);
      expect(s.rejectionWindow, d.rejectionWindow);
      expect(s.travelProvider, d.travelProvider);
      expect(s.defaultTravelMode, d.defaultTravelMode);
      expect(s.askOverMin, d.askOverMin);
      expect(s.osmRoutingUrl, '');
      expect(s.osmGeocodingUrl, '');
    });

    test('wrong shapes are reported', () {
      final r = parseSettings(
        'time = 3\nslot = "x"\nplace = [1, 2]\n[calendars]\nread = [1]\n',
      );
      expect(
        r.warnings.map((w) => w.path),
        containsAll(['time', 'slot', 'place', 'calendars.read']),
      );
      expect(r.error, isNull);
    });

    test('valid time zone names pass', () {
      for (final z in [
        'device',
        'UTC',
        'Europe/London',
        'America/Argentina/Buenos_Aires',
        'Etc/GMT+5',
        'America/Port-au-Prince',
      ]) {
        expect(
          parseSettings('[time]\ntime_zone = "$z"\n').warnings,
          isEmpty,
          reason: z,
        );
      }
    });

    test('integers are accepted where a number is expected', () {
      final r = parseSettings('[scheduler]\nrejection_limit = 1\n');
      expect(r.settings.rejectionLimit, 1.0);
      expect(r.warnings, isEmpty);
    });

    test('a newer version is noted but still read', () {
      final r = parseSettings(
        'version = 9\n[travel]\nprovider = "osm"\nfuture = true\n',
      );
      expect(
        r.warnings.map((w) => w.path),
        containsAll(['version', 'travel.future']),
      );
      expect(r.settings.travelProvider, TravelProvider.osm);
    });
  });

  group('unknown settings are kept', () {
    test('at the top level, in tables, and inside list entries', () {
      const text = '''
version = 1
theme = "dark"
[travel]
provider = "google"
future_key = 42
[[slot]]
name = "Lunch"
start = "12:00"
end = "13:00"
days = "weekdays"
rule = "blocked"
severity = "soft"
colour = "amber"
[[place]]
name = "Home"
address = "1 A St"
wifi = "home-net"
''';
      final r = parseSettings(text);
      expect(
        r.warnings.map((w) => w.path),
        containsAll([
          'theme',
          'travel.future_key',
          'slot[0].colour',
          'place[0].wifi',
        ]),
      );
      final again = settingsToToml(r.settings);
      expect(again, contains('theme'));
      expect(again, contains('future_key'));
      expect(again, contains('colour'));
      expect(again, contains('wifi'));
      expect(settingsToToml(parseSettings(again).settings), again);
    });
  });

  test('clock times read and write as HH:MM', () {
    expect(parseClock('9:05'), 545);
    expect(parseClock(' 23:59 '), 1439);
    expect(parseClock('00:00'), 0);
    for (final bad in ['24:00', '12:60', '9', '', 'ab:cd', '12:5']) {
      expect(parseClock(bad), isNull, reason: bad);
    }
    expect(formatClock(545), '09:05');
    expect(formatClock(0), '00:00');
  });

  group('slots', () {
    test('invalid slots are skipped one by one', () {
      final r = parseSettings('''
[[slot]]
name = "Good"
start = "09:00"
end = "10:00"
[[slot]]
name = ""
start = "09:00"
end = "10:00"
[[slot]]
name = "Bad time"
start = "25:00"
end = "10:00"
[[slot]]
name = "Empty"
start = "09:00"
end = "09:00"
[[slot]]
name = "Bad days"
start = "09:00"
end = "10:00"
days = "someday"
''');
      expect(r.settings.slots.map((s) => s.name), ['Good']);
      final bad = r.warnings
          .where((w) => w.path.startsWith('slot['))
          .map((w) => w.path.split('.').first)
          .toSet();
      expect(bad, {'slot[1]', 'slot[2]', 'slot[3]', 'slot[4]'});
    });

    test('a context slot without contexts is treated as free', () {
      final r = parseSettings(
        '[[slot]]\nname = "X"\nstart = "09:00"\nend = "10:00"\nrule = "context"\n',
      );
      expect(r.settings.slots.single.rule, SlotRule.free);
      expect(r.warnings, isNotEmpty);
    });

    test('contexts are cleaned', () {
      final r = parseSettings(
        '[[slot]]\nname = "X"\nstart = "9:00"\nend = "10:00"\nrule = "context"\ncontexts = ["@Work", " deep "]\n',
      );
      expect(r.settings.slots.single.contexts, ['work', 'deep']);
      expect(r.settings.slots.single.startMin, 540);
    });

    test('day lists', () {
      expect(parseDays('daily'), {1, 2, 3, 4, 5, 6, 7});
      expect(parseDays('Mon-Fri'), {1, 2, 3, 4, 5});
      expect(parseDays('sat, sun'), {6, 7});
      expect(parseDays('fri-mon'), {5, 6, 7, 1});
      expect(parseDays('mon,wed-thu'), {1, 3, 4});
      expect(parseDays('weekends'), {6, 7});
      for (final bad in ['', 'funday', 'mon-', 'mon,,tue', '-fri']) {
        expect(parseDays(bad), isNull, reason: '"$bad"');
      }
    });

    test(
      'formatting days reads back to the same days for every combination',
      () {
        for (var mask = 1; mask < 128; mask++) {
          final days = {
            for (var d = 0; d < 7; d++)
              if (mask & (1 << d) != 0) d + 1,
          };
          expect(parseDays(formatDays(days)), days, reason: formatDays(days));
        }
        expect(formatDays({1, 2, 3, 4, 5}), 'mon-fri');
        expect(formatDays({6, 7}), 'sat,sun');
        expect(formatDays({1, 2, 3, 4, 5, 6, 7}), 'daily');
      },
    );
  });

  group('places', () {
    test('duplicates and nameless places are skipped', () {
      final r = parseSettings('''
[[place]]
name = "Home"
[[place]]
name = "home"
[[place]]
address = "nowhere"
[[place]]
name = "Gym"
contexts = ["@Health"]
''');
      expect(r.settings.places.map((p) => p.name), ['Home', 'Gym']);
      expect(r.settings.places.last.contexts, ['health']);
      expect(r.warnings.length, 2);
    });
  });

  group('compiled slot rules', () {
    final grid = compileSlots(Settings.defaults().slots);
    int cell(int h, [int m = 0]) => (h * 60 + m) ~/ 30;

    test(
      'sleep is hard blocked from 23:00 to 07:00 every day, across midnight',
      () {
        for (var d = 0; d < 7; d++) {
          for (var c = 0; c < cell(7); c++) {
            expect(grid[d][c].isHardBlocked, isTrue, reason: 'day $d cell $c');
          }
          for (var c = cell(23); c < 48; c++) {
            expect(grid[d][c].isHardBlocked, isTrue, reason: 'day $d cell $c');
          }
          expect(grid[d][cell(7)].isHardBlocked, isFalse);
          expect(grid[d][cell(22, 30)].isHardBlocked, isFalse);
        }
      },
    );

    test('office hours are a context rule on weekdays only', () {
      for (var d = 0; d < 5; d++) {
        expect(grid[d][cell(8, 30)].rule, SlotRule.free);
        expect(grid[d][cell(9)].rule, SlotRule.context);
        expect(grid[d][cell(9)].contexts, {'work', 'admin'});
        expect(grid[d][cell(16, 30)].rule, SlotRule.context);
        expect(grid[d][cell(17)].rule, SlotRule.free);
      }
      expect(grid[5][cell(10)].rule, SlotRule.free);
      expect(grid[6][cell(10)].rule, SlotRule.free);
    });

    test('a weekday night spills into the next day', () {
      final g = compileSlots(const [
        TimeSlot(
          name: 'Late',
          startMin: 1380,
          endMin: 360,
          days: {5},
          rule: SlotRule.blocked,
          severity: Severity.soft,
        ),
      ]);
      expect(g[4][cell(23)].rule, SlotRule.blocked);
      expect(g[5][cell(2)].rule, SlotRule.blocked);
      expect(g[5][cell(6)].rule, SlotRule.free);
      expect(g[0][cell(2)].rule, SlotRule.free);
      final sunday = compileSlots(const [
        TimeSlot(
          name: 'Late',
          startMin: 1380,
          endMin: 360,
          days: {7},
          rule: SlotRule.blocked,
        ),
      ]);
      expect(sunday[0][cell(2)].rule, SlotRule.blocked);
    });

    test(
      'a block covers every cell it touches, a context rule only whole cells',
      () {
        final g = compileSlots(const [
          TimeSlot(
            name: 'B',
            startMin: 9 * 60 + 15,
            endMin: 10 * 60 + 15,
            days: {1},
            rule: SlotRule.blocked,
          ),
          TimeSlot(
            name: 'C',
            startMin: 14 * 60 + 15,
            endMin: 15 * 60 + 15,
            days: {1},
            rule: SlotRule.context,
            contexts: ['x'],
          ),
        ]);
        expect(
          [for (var c = cell(8, 30); c <= cell(10, 30); c++) g[0][c].rule.name],
          ['free', 'blocked', 'blocked', 'blocked', 'free'],
        );
        expect(g[0][cell(14)].rule, SlotRule.free);
        expect(g[0][cell(14, 30)].rule, SlotRule.context);
        expect(g[0][cell(15)].rule, SlotRule.free);
      },
    );

    test('overlaps resolve by strength, and contexts combine', () {
      final g = compileSlots(const [
        TimeSlot(
          name: 'a',
          startMin: 540,
          endMin: 720,
          days: {1},
          rule: SlotRule.context,
          contexts: ['a'],
        ),
        TimeSlot(
          name: 'b',
          startMin: 600,
          endMin: 780,
          days: {1},
          rule: SlotRule.context,
          contexts: ['b'],
        ),
        TimeSlot(
          name: 'soft',
          startMin: 660,
          endMin: 720,
          days: {1},
          rule: SlotRule.blocked,
          severity: Severity.soft,
        ),
        TimeSlot(
          name: 'hard',
          startMin: 690,
          endMin: 720,
          days: {1},
          rule: SlotRule.blocked,
          severity: Severity.hard,
        ),
      ]);
      expect(g[0][cell(9)].contexts, {'a'});
      expect(g[0][cell(10)].contexts, {'a', 'b'});
      expect(g[0][cell(11)].rule, SlotRule.blocked);
      expect(g[0][cell(11)].severity, Severity.soft);
      expect(g[0][cell(11, 30)].isHardBlocked, isTrue);
      expect(g[0][cell(12)].contexts, {'b'});
    });
  });

  group('use by the rest of the app', () {
    test('the mapping config numbers places in the order listed', () {
      final s = parseSettings('''
[[place]]
name = "Home"
contexts = ["home"]
[[place]]
name = "Office"
contexts = ["work", "admin"]
[[place]]
name = "Gym"
contexts = ["health"]
[travel]
default_mode = "walk"
[context_kinds]
deep = "deep"
"@sport" = "health"
junk = "nonsense"
''').settings;
      final m = s.mappingConfig(const LocalDate(2026, 12, 21));
      expect(m.placeByName, {'home': 0, 'office': 1, 'gym': 2});
      expect(m.placeOfContext['work'], 1);
      expect(m.placeOfContext['health'], 2);
      expect(m.kindOfContext, {'deep': 0, 'sport': 2});
      expect(m.defaultMode, 2);

      final t = toTask(
        TodoTask.parse('(A) Report @work @deep dur:1h'),
        m,
      ).task!;
      expect((t.kind, t.place, t.mode), (0, 1, 2));
    });

    test('the long trip limit reaches the travel table', () {
      final s = parseSettings('[travel]\nask_over_min = 45\n').settings;
      final t = TravelTimes(
        minutes: {const TravelKey(0, 3, 0): 60},
        askOverMinutes: s.askOverMin,
      );
      expect(t.needsDecision(0, 3, 0), isTrue);
      expect(s.travelTimes.askOverMinutes, 45);
    });
  });
}
