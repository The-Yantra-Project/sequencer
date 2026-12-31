import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:test/test.dart';

import 'sqlite_setup.dart';

final t0 = DateTime.utc(2026, 12, 21, 9);

extension on EventInput {
  EventInput copyWithTitle(String title) => EventInput(
    id: id,
    calendarId: calendarId,
    startAt: startAt,
    endAt: endAt,
    title: title,
    location: location,
    ownership: ownership,
  );
}

/// Stored times come back as local times, so compare the instant.
Matcher sameMoment(DateTime t) =>
    predicate<DateTime>((x) => x.isAtSameMomentAs(t), 'is $t');

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SequencerDatabase db;
  late TasksRepository tasks;
  late PlacementsRepository placements;

  setUp(() {
    db = SequencerDatabase(
      NativeDatabase.memory(setup: SequencerDatabase.configure),
    );
    tasks = TasksRepository(db, random: Random(1));
    placements = PlacementsRepository(db);
  });

  tearDown(() => db.close());

  PlacementInput block(
    String taskId,
    int idx,
    int count,
    DateTime start, {
    int slots = 2,
    PlacementState state = PlacementState.scheduled,
  }) => PlacementInput(
    taskId: taskId,
    chunkIdx: idx,
    chunkCount: count,
    startAt: start,
    endAt: start.add(Duration(minutes: 30 * slots)),
    slots: slots,
    state: state,
  );

  group('tasks', () {
    test(
      'a line is stored, parsed columns are filled and an id is added',
      () async {
        final t = await tasks.add(
          '(A) Write report +work @deep dur:6h due:2026-12-30 win:09:00-13:00 loc:office by:transit own:seq',
          now: t0,
        );
        expect(t.id, hasLength(8));
        expect(t.todo.id, t.id);
        expect(t.row.priority, 'A');
        expect(t.row.due, '2026-12-30');
        expect(t.row.durationMin, 360);
        expect(t.row.winStartMin, 540);
        expect(t.row.winEndMin, 780);
        expect(t.row.place, 'office');
        expect(t.row.travelMode, 1);
        expect(t.row.owned, isTrue);
        expect(t.row.status, TaskStatus.open);
        expect(t.row.createdAt, sameMoment(t0));
        expect(t.row.line, contains('id:${t.id}'));
      },
    );

    test('an existing id is kept and a duplicate is refused', () async {
      await tasks.add('One id:abc123', now: t0);
      expect((await tasks.get('abc123'))!.todo.text, 'One');
      expect(() => tasks.add('Two id:abc123', now: t0), throwsA(anything));
      expect((await tasks.open()).length, 1);
    });

    test('a line with problems is still stored', () async {
      final t = await tasks.add('Pay rent dur:soon', now: t0);
      expect(t.row.durationMin, isNull);
      expect(t.todo.warnings, isNotEmpty);
    });

    test('tags are queryable', () async {
      final t = await tasks.add('Thing +work +work @deep @Deep id:x1', now: t0);
      final rows = await (db.select(
        db.taskTags,
      )..where((r) => r.taskId.equals(t.id))).get();
      expect(rows.map((r) => '${r.kind}:${r.value}').toList()..sort(), [
        'context:Deep',
        'context:deep',
        'project:work',
      ]);
    });

    test('update rewrites columns and tags but keeps the id', () async {
      final t = await tasks.add('Old @a dur:1h id:keep', now: t0);
      final u = (await tasks.update(t.id, 'New +p dur:2h id:other'))!;
      expect(u.id, 'keep');
      expect(u.todo.id, 'keep');
      expect(u.row.durationMin, 120);
      expect(u.row.createdAt, sameMoment(t0));
      final tags = await (db.select(
        db.taskTags,
      )..where((r) => r.taskId.equals('keep'))).get();
      expect(tags.map((r) => r.value), ['p']);
      expect(await tasks.update('missing', 'x'), isNull);
    });

    test('open tasks come oldest first', () async {
      await tasks.add('b id:b', now: t0.add(const Duration(hours: 1)));
      await tasks.add('a id:a', now: t0);
      expect((await tasks.open()).map((t) => t.id), ['a', 'b']);
    });

    test(
      'complete moves the priority into pri: and closes placements',
      () async {
        final t = await tasks.add('(B) Gym dur:1h id:gym', now: t0);
        await placements.apply([block('gym', 0, 1, t0)], replacing: ['gym']);
        final done = (await tasks.complete(t.id, DateTime.utc(2026, 12, 22)))!;
        expect(done.row.status, TaskStatus.done);
        expect(done.row.completedAt, sameMoment(DateTime.utc(2026, 12, 22)));
        expect(done.todo.done, isTrue);
        expect(done.todo.tag('pri'), 'B');
        expect(
          (await placements.forTask('gym')).single.state,
          PlacementState.done,
        );
        expect(await tasks.open(), isEmpty);

        final back = (await tasks.reopen(t.id))!;
        expect(back.row.status, TaskStatus.open);
        expect(back.row.completedAt, isNull);
        expect(back.todo.priority, 'B');
      },
    );

    test('the queue holds open tasks without a live placement', () async {
      await tasks.add('queued id:q', now: t0);
      await tasks.add('placed id:p', now: t0);
      await tasks.add('missed id:m', now: t0);
      await placements.apply([block('p', 0, 1, t0)], replacing: ['p']);
      await placements.apply(
        [block('m', 0, 1, t0, state: PlacementState.missed)],
        replacing: ['m'],
      );
      expect((await tasks.queue()).map((t) => t.id), ['m', 'q']);
    });

    test('deleting a task removes its tags and placements', () async {
      await tasks.add('Gone @x id:gone', now: t0);
      await placements.apply([block('gone', 0, 1, t0)], replacing: ['gone']);
      await tasks.delete('gone');
      expect(await db.select(db.taskTags).get(), isEmpty);
      expect(await db.select(db.placements).get(), isEmpty);
    });
  });

  group('placements', () {
    setUp(() async {
      await tasks.add('A id:a', now: t0);
      await tasks.add('B id:b', now: t0);
    });

    test('apply replaces the blocks of the listed tasks only', () async {
      await placements.apply(
        [
          block('a', 0, 1, t0),
          block('b', 0, 1, t0.add(const Duration(hours: 2))),
        ],
        replacing: ['a', 'b'],
      );
      await placements.apply(
        [
          block('a', 0, 2, t0.add(const Duration(days: 1))),
          block('a', 1, 2, t0.add(const Duration(days: 2))),
        ],
        replacing: ['a'],
      );
      final a = await placements.forTask('a');
      expect(a.map((p) => p.chunkIdx), [0, 1]);
      expect(a.map((p) => p.chunkCount), [2, 2]);
      expect((await placements.forTask('b')).length, 1);
    });

    test('apply is all or nothing', () async {
      await placements.apply([block('a', 0, 1, t0)], replacing: ['a']);
      await expectLater(
        placements.apply(
          [
            block('a', 0, 1, t0.add(const Duration(days: 1))),
            block('nope', 0, 1, t0),
          ],
          replacing: ['a'],
        ),
        throwsA(anything),
      );
      final a = await placements.forTask('a');
      expect(a.single.startAt, sameMoment(t0));
    });

    test('an empty list clears a task', () async {
      await placements.apply([block('a', 0, 1, t0)], replacing: ['a']);
      await placements.apply(const [], replacing: ['a']);
      expect(await placements.forTask('a'), isEmpty);
    });

    test('between returns overlapping blocks in time order', () async {
      await placements.apply(
        [
          block('a', 0, 1, DateTime.utc(2026, 12, 23, 9)),
          block('b', 0, 1, DateTime.utc(2026, 12, 22, 9)),
        ],
        replacing: ['a', 'b'],
      );
      final week = await placements.between(
        DateTime.utc(2026, 12, 21),
        DateTime.utc(2026, 12, 28),
      );
      expect(week.map((p) => p.taskId), ['b', 'a']);
      final one = await placements.between(
        DateTime.utc(2026, 12, 23, 9, 30),
        DateTime.utc(2026, 12, 23, 20),
      );
      expect(one.map((p) => p.taskId), ['a']);
      expect(
        await placements.between(
          DateTime.utc(2026, 12, 23, 10),
          DateTime.utc(2026, 12, 24),
        ),
        isEmpty,
      );
    });

    test(
      'markMissed flags only scheduled blocks of open tasks that have ended',
      () async {
        await placements.apply(
          [block('a', 0, 1, DateTime.utc(2026, 12, 21, 9))],
          replacing: ['a'],
        );
        await placements.apply(
          [block('b', 0, 1, DateTime.utc(2026, 12, 25, 9))],
          replacing: ['b'],
        );
        final missed = await placements.markMissed(DateTime.utc(2026, 12, 22));
        expect(missed, ['a']);
        expect(
          (await placements.forTask('a')).single.state,
          PlacementState.missed,
        );
        expect(
          (await placements.forTask('b')).single.state,
          PlacementState.scheduled,
        );
        expect(
          await placements.markMissed(DateTime.utc(2026, 12, 22)),
          isEmpty,
        );
      },
    );

    test('event id and pin can be set', () async {
      await placements.apply([block('a', 0, 1, t0)], replacing: ['a']);
      final id = (await placements.forTask('a')).single.id;
      await placements.setEventId(id, 'evt1');
      await placements.setPinned(id, true);
      final p = (await placements.forTask('a')).single;
      expect(p.eventId, 'evt1');
      expect(p.pinned, isTrue);
    });
  });

  group('places', () {
    test('save, update and look up by context', () async {
      final places = PlacesRepository(db);
      await places.save(
        'Office',
        '200 Market Square',
        contexts: ['@work'.substring(1), 'Admin'],
      );
      await places.save(
        'Gym',
        '8 Park Road',
        lat: 53.8,
        lng: -1.5,
        contexts: ['health'],
      );
      final updated = await places.save(
        'Office',
        '1 New Street',
        contexts: ['work'],
      );
      expect(updated.row.address, '1 New Street');
      expect(updated.contexts, ['work']);
      expect((await places.all()).map((p) => p.name), ['Office', 'Gym']);
      expect((await places.defaultFor('HEALTH'))!.name, 'Gym');
      expect(await places.defaultFor('admin'), isNull);
      await places.setCoordinates('Office', 51.5, -0.12);
      expect((await places.byName('Office'))!.row.lat, 51.5);
      expect((await places.byName('Office'))!.row.lng, -0.12);
      await places.delete('Gym');
      expect(await places.byName('Gym'), isNull);
      expect(await db.select(db.placeContexts).get(), hasLength(1));
    });
  });

  group('travel', () {
    late TravelRepository travel;
    setUp(() => travel = TravelRepository(db));

    test('rules are set, replaced and cleared', () async {
      await travel.setRule(0, 3, 1, TravelPolicyKind.fixed, fixedMinutes: 120);
      await travel.setRule(0, 3, 1, TravelPolicyKind.none);
      await travel.setRule(1, 2, 0, TravelPolicyKind.full);
      final rules = await travel.rules();
      expect(rules, hasLength(2));
      expect(
        rules.firstWhere((r) => r.toPlace == 3).policy,
        TravelPolicyKind.none,
      );
      await travel.clearRule(1, 2, 0);
      expect(await travel.rules(), hasLength(1));
    });

    test('cached times expire', () async {
      final key = TravelRepository.cacheKey(1, 2, 1, 'weekday-am');
      await travel.putCache(key, 'osm', 25, meters: 4100, now: t0);
      expect(
        (await travel.cached(
          key,
          maxAge: const Duration(days: 7),
          now: t0.add(const Duration(days: 3)),
        ))!.minutes,
        25,
      );
      expect(
        await travel.cached(
          key,
          maxAge: const Duration(days: 7),
          now: t0.add(const Duration(days: 8)),
        ),
        isNull,
      );
      await travel.putCache(
        key,
        'google',
        30,
        now: t0.add(const Duration(days: 8)),
      );
      expect(
        (await travel.cached(
          key,
          maxAge: const Duration(days: 7),
          now: t0.add(const Duration(days: 9)),
        ))!.minutes,
        30,
      );
      expect(await travel.clearCache(), 1);

      await travel.putCache(
        TravelRepository.cacheKey(1, 2, 0, 'any'),
        'osm',
        5,
        now: t0,
      );
      await travel.putCache(
        TravelRepository.cacheKey(2, 1, 0, 'any'),
        'osm',
        5,
        now: t0,
      );
      await travel.putCache(
        TravelRepository.cacheKey(12, 2, 0, 'any'),
        'osm',
        5,
        now: t0,
      );
      await travel.putCache(
        TravelRepository.cacheKey(2, 11, 0, 'any'),
        'osm',
        5,
        now: t0,
      );
      await travel.putCache(
        TravelRepository.cacheKey(2, 3, 0, 'any'),
        'osm',
        5,
        now: t0,
      );
      expect(
        await travel.clearCacheForPlace(1),
        2,
        reason: 'only trips of place 1, not 11 or 12',
      );
      expect(
        (await travel.fresh(
          maxAge: const Duration(days: 1),
          now: t0,
        )).keys.toSet(),
        {'12>2|0|any', '2>11|0|any', '2>3|0|any'},
      );
    });

    test(
      'replacing blocks keeps the calendar event of an unchanged one',
      () async {
        TravelBlockInput b(
          String from,
          String to,
          int hour, {
          int minutes = 30,
          String? event,
        }) => TravelBlockInput(
          fromKey: from,
          toKey: to,
          startAt: DateTime.utc(2026, 12, 22, hour),
          endAt: DateTime.utc(2026, 12, 22, hour, minutes),
          mode: 1,
          minutes: minutes,
          source: TravelSourceKind.provider,
          eventId: event,
        );
        await travel.replaceBlocks([
          b('a', 'b', 9, event: 'e1'),
          b('b', 'c', 11, event: 'e2'),
        ]);
        await travel.replaceBlocks([
          b('a', 'b', 9),
          b('b', 'c', 12),
          b('c', 'd', 15),
        ]);
        final rows = {
          for (final r in await travel.blocks()) '${r.fromKey}>${r.toKey}': r,
        };
        expect(rows['a>b']!.eventId, 'e1');
        expect(rows['b>c']!.eventId, isNull);
        expect(rows['c>d']!.eventId, isNull);
        expect(rows, hasLength(3));
      },
    );

    test('the same pair cannot be stored twice', () async {
      final one = TravelBlockInput(
        fromKey: 'a',
        toKey: 'b',
        startAt: t0,
        endAt: t0.add(const Duration(minutes: 30)),
        mode: 1,
        minutes: 30,
        source: TravelSourceKind.estimate,
      );
      await expectLater(travel.replaceBlocks([one, one]), throwsA(anything));
      expect(await travel.blocks(), isEmpty);
    });
  });

  group('learning', () {
    test(
      'decisions keep their feature rows and report the accept rate',
      () async {
        final d = DecisionsRepository(db);
        for (var i = 0; i < 6; i++) {
          await d.log(
            proposalId: 'p$i',
            candidates: [
              [1.0 * i, 2.5],
              [0.0, 0.5],
            ],
            accepted: i.isEven,
            mode: 'model',
            now: t0.add(Duration(minutes: i)),
          );
        }
        await d.log(
          proposalId: 'alg',
          candidates: [
            [1.0],
          ],
          accepted: false,
          mode: 'algorithm',
          now: t0.add(const Duration(hours: 1)),
        );
        final recent = await d.recent(2);
        expect(recent.first.proposalId, 'alg');
        expect(DecisionsRepository.candidates(recent.last), [
          [5.0, 2.5],
          [0.0, 0.5],
        ]);
        final all = await d.acceptRate(10);
        expect((all.accepted, all.total), (3, 6));
        expect(all.rate, 0.5);
        final last3 = await d.acceptRate(3);
        expect((last3.accepted, last3.total), (1, 3));
        expect(await d.count(), 7);
        for (var k = 0; k < 3; k++) {
          await d.log(
            proposalId: 'split',
            taskId: 'big',
            candidates: [
              [1.0],
            ],
            accepted: false,
            mode: 'model',
            now: t0.add(const Duration(days: 1)),
          );
        }
        final grouped = await d.acceptRate(2);
        expect(
          (grouped.accepted, grouped.total),
          (0, 2),
          reason: 'three chunks of one task count once',
        );
        expect((await DecisionsRepository(db).acceptRate(0)).rate, isNull);
      },
    );

    test('learned weights survive and can be reset', () async {
      final s = ScorerRepository(db);
      expect(await s.loadWeights(), isNull);
      await s.saveWeights('{"a":1}', decisionsSeen: 12, now: t0);
      await s.saveWeights('{"a":2}', decisionsSeen: 13, now: t0);
      expect(await s.loadWeights(), '{"a":2}');
      expect(await s.decisionsSeen(), 13);
      await s.reset();
      expect(await s.loadWeights(), isNull);
      expect(await s.decisionsSeen(), 0);
    });

    test('the scorer json round trips through the database', () async {
      final s = ScorerRepository(db);
      final n = featureNames.length;
      final scorer = LinearScorer(
        weights: List.generate(n, (i) => i / 10),
        mean: List.filled(n, 0.5),
        std: List.filled(n, 2.0),
      );
      await s.saveWeights(scorer.toJson(), decisionsSeen: 1, now: t0);
      final back = LinearScorer.fromJson((await s.loadWeights())!);
      expect(back.weights, scorer.weights);
    });

    test('sync tokens are saved and cleared', () async {
      final sync = SyncStateRepository(db);
      expect(await sync.get('primary'), isNull);
      await sync.save('primary', syncToken: 'tok1', now: t0);
      await sync.save(
        'primary',
        syncToken: 'tok2',
        now: t0.add(const Duration(minutes: 5)),
      );
      expect((await sync.get('primary'))!.syncToken, 'tok2');
      await sync.clearToken('primary');
      final s = (await sync.get('primary'))!;
      expect(s.syncToken, isNull);
      expect(s.lastSyncAt, sameMoment(t0.add(const Duration(minutes: 5))));
    });
  });

  group('settings document', () {
    test('nothing saved gives the defaults', () async {
      final r = await SettingsRepository(db).load();
      expect(r.warnings, isEmpty);
      expect(r.settings.slots.length, Settings.defaults().slots.length);
      expect(await SettingsRepository(db).exportToml(), isNull);
    });

    test('saved settings load back, and places follow the document', () async {
      final repo = SettingsRepository(db);
      final places = PlacesRepository(db);
      final s = Settings.defaults().copyWith(
        askOverMin: 120,
        places: const [
          PlaceSetting(name: 'Home', address: '1 A St', contexts: ['home']),
          PlaceSetting(name: 'Gym', address: '8 Park Rd', contexts: ['health']),
        ],
      );
      await repo.save(s, now: t0);
      expect((await repo.load()).settings.askOverMin, 120);
      expect((await places.all()).map((p) => p.name), ['Home', 'Gym']);

      await places.save(
        'Gym',
        '8 Park Rd',
        lat: 53.8,
        lng: -1.5,
        contexts: ['health'],
      );
      await repo.save(
        s.copyWith(
          places: const [
            PlaceSetting(
              name: 'Gym',
              address: '8 Park Rd',
              contexts: ['health'],
            ),
          ],
        ),
        now: t0,
      );
      final gym = (await places.byName('Gym'))!;
      expect(
        gym.row.lat,
        53.8,
        reason: 'coordinates are kept while the address is unchanged',
      );
      expect(await places.byName('Home'), isNull);

      await repo.save(
        s.copyWith(
          places: const [
            PlaceSetting(
              name: 'Gym',
              address: 'New address',
              contexts: ['health'],
            ),
          ],
        ),
        now: t0,
      );
      expect(
        (await places.byName('Gym'))!.row.lat,
        isNull,
        reason: 'a new address needs geocoding again',
      );
    });

    test('saving twice keeps one row', () async {
      final repo = SettingsRepository(db);
      await repo.save(Settings.defaults(), now: t0);
      await repo.save(Settings.defaults().copyWith(bufferMin: 5), now: t0);
      expect(await db.select(db.appSettings).get(), hasLength(1));
      expect((await repo.load()).settings.bufferMin, 5);
    });

    test('importing bad TOML leaves the saved settings alone', () async {
      final repo = SettingsRepository(db);
      await repo.save(Settings.defaults().copyWith(bufferMin: 15), now: t0);
      final bad = await repo.import('this = = not toml', now: t0);
      expect(bad.error, isNotNull);
      expect((await repo.load()).settings.bufferMin, 15);
      final ok = await repo.import(
        '[scheduling]\nbuffer_min = 20\nmystery = 1\n',
        now: t0,
      );
      expect(ok.error, isNull);
      expect(ok.warnings, isNotEmpty);
      expect((await repo.load()).settings.bufferMin, 20);
      expect(await repo.exportToml(), contains('mystery'));
    });
  });

  group('events', () {
    test('upsert and range queries', () async {
      final events = EventsRepository(db);
      EventInput e(String id, int day, {Ownership o = Ownership.protected}) =>
          EventInput(
            id: id,
            calendarId: 'primary',
            startAt: DateTime.utc(2026, 12, day, 9),
            endAt: DateTime.utc(2026, 12, day, 10),
            title: 'Meeting $id',
            location: 'Office',
            ownership: o,
          );
      await events.upsertAll([e('b', 22), e('a', 21), e('late', 30)], now: t0);
      await events.upsertAll([e('a', 21).copyWithTitle('Renamed')], now: t0);
      final week = await events.between(
        DateTime.utc(2026, 12, 21),
        DateTime.utc(2026, 12, 28),
      );
      expect(week.map((r) => r.id), ['a', 'b']);
      expect(week.first.title, 'Renamed');
      expect(week.first.ownership, Ownership.protected);
      await events.delete('b', 'primary');
      expect(
        (await events.between(
          DateTime.utc(2026, 12, 21),
          DateTime.utc(2026, 12, 28),
        )).length,
        1,
      );
    });
  });

  test('travel blocks are replaced only inside the given range', () async {
    final travel = TravelRepository(db);
    TravelBlockInput b(String from, int day) => TravelBlockInput(
      fromKey: from,
      toKey: 'x',
      startAt: DateTime.utc(2026, 12, day, 9),
      endAt: DateTime.utc(2026, 12, day, 9, 30),
      mode: 1,
      minutes: 30,
      source: TravelSourceKind.estimate,
    );
    await travel.replaceBlocks([b('w1', 22), b('w2', 30)]);
    await travel.replaceBlocks(
      [b('w1new', 23)],
      within: (DateTime.utc(2026, 12, 21), DateTime.utc(2026, 12, 28)),
    );
    final all = (await travel.blocks()).map((r) => r.fromKey).toList();
    expect(all, ['w1new', 'w2']);
    expect(
      (await travel.blocks(
        within: (DateTime.utc(2026, 12, 28), DateTime.utc(2027, 1, 4)),
      )).map((r) => r.fromKey),
      ['w2'],
    );
  });

  group('device state and the acceptance window', () {
    test('values are stored, replaced and removed', () async {
      final s = AppStateRepository(db);
      expect(await s.get('k'), isNull);
      await s.set('k', 'a');
      await s.set('k', 'b');
      expect(await s.get('k'), 'b');
      await s.setTime('t', t0);
      expect((await s.getTime('t'))!.isAtSameMomentAs(t0), isTrue);
      await s.set('bad', 'not a time');
      expect(await s.getTime('bad'), isNull);
      await s.remove('k');
      expect(await s.get('k'), isNull);
    });

    test('the acceptance rate can start from a moment', () async {
      final d = DecisionsRepository(db);
      for (var i = 0; i < 6; i++) {
        await d.log(
          proposalId: 'p$i',
          taskId: 't$i',
          candidates: [
            [1.0],
          ],
          accepted: i >= 3,
          mode: 'model',
          now: t0.add(Duration(hours: i)),
        );
      }
      expect((await d.acceptRate(10)).total, 6);
      final since = t0.add(const Duration(hours: 2));
      final fresh = await d.acceptRate(10, since: since);
      expect(
        (fresh.accepted, fresh.total),
        (3, 3),
        reason: 'strictly after the moment',
      );
      expect(
        (await d.acceptRate(10, since: t0.add(const Duration(days: 1)))).total,
        0,
      );
      expect(
        (await d.latestModelDecision())!.isAtSameMomentAs(
          t0.add(const Duration(hours: 5)),
        ),
        isTrue,
      );
      await d.log(
        proposalId: 'x',
        candidates: [
          [1.0],
        ],
        accepted: true,
        mode: 'edit',
        now: t0.add(const Duration(days: 2)),
      );
      expect(
        (await d.latestModelDecision())!.isAtSameMomentAs(
          t0.add(const Duration(hours: 5)),
        ),
        isTrue,
        reason: 'only model decisions',
      );
    });
  });

  group('feedback', () {
    test('user moves are queued until learned from', () async {
      final moves = UserMovesRepository(db);
      final a = await moves.add(
        taskId: 't',
        chunkIdx: 0,
        fromStart: t0,
        toStart: t0.add(const Duration(hours: 5)),
        toEnd: t0.add(const Duration(hours: 6)),
        slots: 2,
        source: 'edit',
        now: t0,
      );
      await moves.add(
        taskId: 'u',
        chunkIdx: 0,
        toStart: t0,
        toEnd: t0.add(const Duration(hours: 1)),
        slots: 2,
        source: 'adopt',
        now: t0.add(const Duration(minutes: 1)),
      );
      expect((await moves.pending()).map((m) => m.taskId), ['t', 'u']);
      expect((await moves.pending()).last.fromStart, isNull);
      await moves.markLearned(a, t0);
      expect((await moves.pending()).map((m) => m.taskId), ['u']);
      expect(await moves.count(), 2);
    });

    test('questions are counted by time and answered once', () async {
      final asks = FeedbackAsksRepository(db);
      expect(await asks.latest(), isNull);
      final first = await asks.add('t', t0);
      await asks.add('u', t0.add(const Duration(days: 3)));
      expect(await asks.countSince(t0.add(const Duration(days: 1))), 1);
      expect(await asks.countSince(t0), 2);
      await asks.answer(first, picked: true, now: t0);
      expect((await asks.latest())!.taskId, 'u');
      final all = await db.select(db.feedbackAsks).get();
      expect(all.firstWhere((a) => a.id == first).picked, isTrue);
    });
  });

  test('opening without the foreign key setting fails loudly', () async {
    final bare = SequencerDatabase(NativeDatabase.memory());
    await expectLater(
      bare.select(bare.tasks).get(),
      throwsA(isA<StateError>()),
    );
    await bare.close();
  });

  test('foreign keys are enforced', () async {
    await expectLater(
      db
          .into(db.placements)
          .insert(
            PlacementsCompanion.insert(
              taskId: 'ghost',
              chunkIdx: 0,
              chunkCount: 1,
              startAt: t0,
              endAt: t0,
              slots: 1,
              state: PlacementState.scheduled,
            ),
          ),
      throwsA(anything),
    );
  });

  test('a stored line maps to a schedulable task', () async {
    final t = await tasks.add(
      '(A) Report @deep dur:2h due:2026-12-23 loc:office id:r1',
      now: t0,
    );
    final m = toTask(
      t.todo,
      MappingConfig(
        weekStart: const LocalDate(2026, 12, 21),
        kindOfContext: const {'deep': 0},
        placeByName: const {'office': 1},
      ),
    );
    expect(m.task!.slots, 5);
    expect(m.task!.dueDay, 2);
    expect(m.task!.place, 1);
    expect(m.task!.kind, 0);
  });
}
