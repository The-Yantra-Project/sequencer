import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';
import 'package:test/test.dart';

import 'fake_calendar.dart';
import 'sqlite_setup.dart';

DateTime at(int day, int hour, [int minute = 0]) =>
    DateTime.utc(2026, 12, day, hour, minute);

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SequencerDatabase db;
  late FakeCalendar cal;
  late SyncEngine engine;
  late TasksRepository tasks;
  late PlacementsRepository placements;
  late EventsRepository events;
  late TravelRepository travel;
  late PlanningService planner;
  final now = at(21, 6);

  Settings base() => Settings.defaults().copyWith(
    places: const [
      PlaceSetting(name: 'Home', address: '1 Home St', contexts: ['home']),
      PlaceSetting(
        name: 'Office',
        address: '2 Work Rd',
        contexts: ['work', 'admin'],
      ),
      PlaceSetting(name: 'Gym', address: '3 Gym Ln', contexts: ['health']),
    ],
  );

  Future<void> planAndApply({DateTime? at0}) async {
    final p = await planner.plan(now: at0 ?? now);
    await planner.apply(p);
  }

  setUp(() async {
    db = SequencerDatabase(
      NativeDatabase.memory(setup: SequencerDatabase.configure),
    );
    cal = FakeCalendar();
    engine = SyncEngine(db, cal);
    tasks = TasksRepository(db, random: Random(1));
    placements = PlacementsRepository(db);
    events = EventsRepository(db);
    travel = TravelRepository(db);
    planner = PlanningService(
      db,
      zone: const FixedOffsetZone(Duration.zero),
      random: Random(2),
    );
    await SettingsRepository(db).save(base(), now: now);
  });

  tearDown(() => db.close());

  group('reading the calendar', () {
    test('events are stored, tokens saved, and an unchanged calendar costs nothing', () async {
      cal.addRemote(
        'primary',
        start: at(21, 9),
        end: at(21, 10),
        title: 'Standup',
        location: 'Office',
      );
      cal.addRemote(
        'work@example.com',
        start: at(22, 9),
        end: at(22, 10),
        title: 'Review',
      );
      cal.addRemote(
        'primary',
        start: at(23, 0),
        end: at(24, 0),
        title: 'Birthday',
        allDay: true,
      );
      final r = await engine.pull(now: now);
      expect(r.events, 3);
      expect(r.failures, isEmpty);
      final all = await events.between(at(21, 0), at(28, 0));
      expect(all.map((e) => e.title), ['Standup', 'Review', 'Birthday']);
      expect(all.every((e) => e.ownership == Ownership.protected), isTrue);
      expect(
        (await SyncStateRepository(db).get('me@example.com'))!.syncToken,
        isNotNull,
      );

      cal.log.clear();
      final again = await engine.pull(now: now);
      expect(again.events, 0);
      expect(
        cal.log.every((l) => !l.endsWith('full')),
        isTrue,
        reason: 'incremental reads only',
      );
    });

    test('changes arrive: added, edited and deleted events', () async {
      final a = cal.addRemote(
        'primary',
        start: at(21, 9),
        end: at(21, 10),
        title: 'A',
      );
      final b = cal.addRemote(
        'primary',
        start: at(21, 11),
        end: at(21, 12),
        title: 'B',
      );
      await engine.pull(now: now);
      cal.editRemote(
        a.id,
        title: 'A moved',
        start: at(21, 13),
        end: at(21, 14),
      );
      cal.deleteRemote(b.id);
      cal.addRemote('primary', start: at(22, 9), end: at(22, 10), title: 'C');
      final r = await engine.pull(now: now);
      expect(r.events, 3);
      final titles = (await events.between(
        at(21, 0),
        at(28, 0),
      )).map((e) => '${e.title}@${e.startAt.toUtc().hour}').toList();
      expect(titles, ['A moved@13', 'C@9']);
    });

    test('pages are followed', () async {
      for (var i = 0; i < 5; i++) {
        cal.addRemote(
          'primary',
          start: at(21, 8 + i),
          end: at(21, 9 + i),
          title: 'E$i',
        );
      }
      expect((await engine.pull(now: now)).events, 5);
    });

    test('an expired token triggers a full read that drops events deleted meanwhile', () async {
      final gone = cal.addRemote(
        'primary',
        start: at(21, 9),
        end: at(21, 10),
        title: 'Gone',
      );
      cal.addRemote(
        'primary',
        start: at(21, 11),
        end: at(21, 12),
        title: 'Stays',
      );
      await engine.pull(now: now);
      cal.deleteRemote(gone.id);
      cal.expireTokensBefore = 1000;
      final r = await engine.pull(now: now);
      expect(r.fullReads, 2, reason: 'both calendars expired');
      expect((await events.between(at(21, 0), at(28, 0))).map((e) => e.title), [
        'Stays',
      ]);
    });

    test(
      'only the listed calendars are read, and the write calendar always is',
      () async {
        await SettingsRepository(db).save(
          base().copyWith(
            calendarsRead: ['work@example.com'],
            calendarWrite: 'primary',
          ),
          now: now,
        );
        cal.addRemote(
          'primary',
          start: at(21, 9),
          end: at(21, 10),
          title: 'Mine',
        );
        cal.addRemote(
          'work@example.com',
          start: at(21, 11),
          end: at(21, 12),
          title: 'Work',
        );
        await engine.pull(now: now);
        expect(
          (await events.between(
            at(21, 0),
            at(28, 0),
          )).map((e) => e.title).toSet(),
          {'Mine', 'Work'},
        );
        await SettingsRepository(db).save(
          base().copyWith(calendarsRead: ['primary'], calendarWrite: 'primary'),
          now: now,
        );
        cal.addRemote(
          'work@example.com',
          start: at(22, 11),
          end: at(22, 12),
          title: 'Unseen',
        );
        await engine.pull(now: now);
        expect(
          (await events.between(at(22, 0), at(23, 0))).map((e) => e.title),
          isNot(contains('Unseen')),
        );
      },
    );

    test('one failing calendar does not stop the others', () async {
      final failing = _FailingOnce(cal, 'me@example.com');
      final e = SyncEngine(db, failing);
      cal.addRemote(
        'work@example.com',
        start: at(21, 9),
        end: at(21, 10),
        title: 'Work',
      );
      final r = await e.pull(now: now);
      expect(r.failures, hasLength(1));
      expect((await events.between(at(21, 0), at(28, 0))).map((x) => x.title), [
        'Work',
      ]);
    });
  });

  group('adopting events that describe a task', () {
    test(
      'an event with a todo.txt line becomes a task and is rewritten',
      () async {
        cal.addRemote(
          'primary',
          start: at(21, 9),
          end: at(21, 10),
          title: 'Write report',
          description: '(A) Write report @work dur:2h',
        );
        cal.addRemote(
          'primary',
          start: at(21, 12),
          end: at(21, 13),
          title: 'Lunch',
          description: 'Just some notes about lunch',
        );
        cal.addRemote(
          'work@example.com',
          start: at(21, 14),
          end: at(21, 15),
          title: 'Theirs',
          description: 'Thing dur:1h',
        );
        final r = await engine.pull(now: now);
        expect(r.adopted, 1);
        final open = await tasks.open();
        expect(open.single.todo.text, 'Write report');
        expect(open.single.todo.owned, isTrue);
        expect(open.single.todo.priority, 'A');
        final p = (await placements.forTask(open.single.id)).single;
        expect(p.startAt.isAtSameMomentAs(at(21, 9)), isTrue);
        expect(p.slots, 5, reason: '2h is five 25 minute slots');
        expect(p.endAt.isAtSameMomentAs(at(21, 11, 30)), isTrue);
        expect(p.pinned, isFalse);
        expect(p.eventId, isNotNull);

        final pushed = await engine.push(now: now);
        expect(pushed.updated, 1);
        expect(pushed.created, 0);
        final remote = cal.find(p.eventId!)!;
        expect(remote.privateProps[seqProp], '1');
        expect(remote.privateProps[taskProp], open.single.id);
        expect(remote.description, contains('id:${open.single.id}'));
        expect(remote.description, contains('own:seq'));
        expect(remote.end, at(21, 11, 30));

        expect((await engine.pull(now: now)).adopted, 0);
        expect((await engine.push(now: now)).changedAnything, isFalse);
        expect(await tasks.open(), hasLength(1));
        final adopt = (await UserMovesRepository(db).pending()).single;
        expect((adopt.source, adopt.taskId), ('adopt', open.single.id));
        expect(adopt.fromStart, isNull);
        expect(adopt.toStart.isAtSameMomentAs(at(21, 9)), isTrue);
      },
    );
  });

  group('writing placements and travel', () {
    test(
      'placements and trips become events, and a second sync writes nothing',
      () async {
        await tasks.add(
          '(A) Report @work dur:2h due:2026-12-21 id:rep',
          now: now,
        );
        await tasks.add(
          '(B) Gym @health loc:gym dur:1h due:2026-12-21 id:gym',
          now: now,
        );
        await tasks.add('(C) Huge writing dur:20h id:huge', now: now);
        await planAndApply();
        final r = await engine.sync(now: now);
        expect(r.push.failures, isEmpty);
        final remote = cal.live('me@example.com');
        final titles = remote.map((e) => e.title).toList();
        expect(titles, containsAll(['Report', 'Gym']));
        expect(
          titles.where((t) => t.startsWith('Huge writing')).length,
          greaterThan(1),
          reason: 'a split task has a numbered event per chunk',
        );
        expect(titles.any((t) => t.contains('(1/')), isTrue);
        expect(titles.any((t) => t.startsWith('Travel')), isTrue);
        for (final p in await placements.onCalendar()) {
          expect(p.eventId, isNotNull);
          final e = cal.find(p.eventId!)!;
          expect(
            e.start.isAtSameMomentAs(p.startAt) &&
                e.end.isAtSameMomentAs(p.endAt),
            isTrue,
          );
          expect(e.privateProps[taskProp], p.taskId);
        }
        expect(
          remote.where((e) => e.privateProps[kindProp] == 'travel'),
          hasLength((await travel.blocks()).length),
        );

        cal.log.clear();
        final again = await engine.sync(now: now);
        expect(again.push.changedAnything, isFalse);
        expect(
          again.pull.adopted + again.pull.movedByUser + again.pull.dropped,
          0,
        );
        expect(
          cal.log.where(
            (l) =>
                l.startsWith('insert') ||
                l.startsWith('update') ||
                l.startsWith('delete'),
          ),
          isEmpty,
        );
      },
    );

    test('a moved task updates its event in place', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await planAndApply();
      await engine.sync(now: now);
      final first = (await placements.forTask('rep')).single;
      await events.upsertAll([
        EventInput(
          id: 'x',
          calendarId: 'me@example.com',
          startAt: first.startAt,
          endAt: first.endAt,
          title: 'Clash',
        ),
      ], now: now);
      await planAndApply();
      final r = await engine.push(now: now);
      expect(r.updated, 1);
      expect(r.created, 0);
      final moved = (await placements.forTask('rep')).single;
      expect(moved.eventId, first.eventId);
      expect(
        cal.find(moved.eventId!)!.start.isAtSameMomentAs(moved.startAt),
        isTrue,
      );
      expect(cal.live('me@example.com'), hasLength(1));
    });

    test(
      'a deleted task removes its events, a finished task keeps them',
      () async {
        await tasks.add('Keep dur:1h id:keep', now: now);
        await tasks.add('Drop dur:1h id:drop', now: now);
        await planAndApply();
        await engine.sync(now: now);
        expect(cal.live('me@example.com'), hasLength(2));
        await tasks.delete('drop');
        await tasks.complete('keep', now);
        final r = await engine.push(now: now);
        expect(r.deleted, 1);
        expect(cal.live('me@example.com').map((e) => e.title), ['Keep']);
      },
    );

    test('a task pushed out of the week loses its event', () async {
      await tasks.add('Huge dur:200h id:huge', now: now);
      await tasks.add('Small dur:1h id:small', now: now);
      await planAndApply();
      await engine.sync(now: now);
      expect(cal.live('me@example.com').map((e) => e.title), ['Small']);
    });

    test('events are written only to the write calendar', () async {
      await SettingsRepository(db)
          .save(base().copyWith(calendarWrite: 'work@example.com'), now: now);
      await tasks.add('Thing dur:1h id:t', now: now);
      await planAndApply();
      await engine.sync(now: now);
      expect(cal.live('work@example.com'), hasLength(1));
      expect(cal.live('me@example.com'), isEmpty);
    });
  });

  group('when the calendar and the app disagree', () {
    for (final (name, change) in [
      ('stretched', const Duration(minutes: 60)),
      ('shortened', const Duration(minutes: -30)),
    ]) {
      test(
        'an owned event $name in Google is accepted and the task takes that long',
        () async {
          await tasks.add('Report dur:1h id:rep', now: now);
          await planAndApply();
          await engine.sync(now: now);
          final p = (await placements.forTask('rep')).single;
          cal.editRemote(
            p.eventId!,
            start: p.startAt,
            end: p.endAt.add(change),
          );
          final r = await engine.pull(now: now);
          expect((r.movedByUser, r.resizedByUser), (1, 1));

          final resized = (await placements.forTask('rep')).single;
          expect(resized.slots, p.slots + change.inMinutes ~/ 30);
          expect(resized.pinned, isTrue);
          expect(
            (await tasks.get('rep'))!.todo.tag('dur'),
            '${resized.slots * workMin}m',
          );

          cal.log.clear();
          expect(
            (await engine.push(now: now)).changedAnything,
            isFalse,
            reason: 'the app does not undo it',
          );
          final plan = await planner.plan(now: now);
          expect(
            plan.changes.firstWhere((c) => c.taskId == 'rep').kind,
            ChangeKind.unchanged,
          );
          expect((await placements.forTask('rep')).single.slots, resized.slots);
        },
      );
    }

    test(
      'moving an owned event without changing its length leaves dur alone',
      () async {
        await tasks.add('Report dur:1h id:rep', now: now);
        await planAndApply();
        await engine.sync(now: now);
        final p = (await placements.forTask('rep')).single;
        cal.editRemote(
          p.eventId!,
          start: at(23, 15),
          end: at(23, 15).add(p.endAt.difference(p.startAt)),
        );
        final r = await engine.pull(now: now);
        expect((r.movedByUser, r.resizedByUser), (1, 0));
        expect((await tasks.get('rep'))!.todo.tag('dur'), '1h');
      },
    );

    test('an owned event moved in Google is accepted and pinned', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await planAndApply();
      await engine.sync(now: now);
      final p = (await placements.forTask('rep')).single;
      cal.editRemote(
        p.eventId!,
        start: at(23, 15),
        end: at(23, 15).add(p.endAt.difference(p.startAt)),
      );
      final r = await engine.pull(now: now);
      expect(r.movedByUser, 1);
      final moved = (await placements.forTask('rep')).single;
      expect(moved.startAt.isAtSameMomentAs(at(23, 15)), isTrue);
      expect(moved.pinned, isTrue);
      final learnt = (await UserMovesRepository(db).pending()).single;
      expect(
        (learnt.source, learnt.taskId, learnt.slots),
        ('edit', 'rep', moved.slots),
      );
      expect(learnt.fromStart!.isAtSameMomentAs(p.startAt), isTrue);
      expect(learnt.toStart.isAtSameMomentAs(at(23, 15)), isTrue);
      cal.log.clear();
      expect(
        (await engine.push(now: now)).changedAnything,
        isFalse,
        reason: 'the app does not undo the move',
      );

      await tasks.add('(A) Urgent dur:1h due:2026-12-23 id:urgent', now: now);
      final plan = await planner.plan(now: now);
      expect(
        plan.changes.firstWhere((c) => c.taskId == 'rep').kind,
        ChangeKind.unchanged,
      );
    });

    test('a block moved by the app but not yet written is not mistaken for a move by the user', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await planAndApply();
      await engine.sync(now: now);
      final before = (await placements.forTask('rep')).single;
      await events.upsertAll([
        EventInput(
          id: 'x',
          calendarId: 'me@example.com',
          startAt: before.startAt,
          endAt: before.endAt,
          title: 'Clash',
        ),
      ], now: now);
      await planAndApply();
      final moved = (await placements.forTask('rep')).single;
      expect(moved.startAt.isAtSameMomentAs(before.startAt), isFalse);

      final r = await engine.pull(now: now);
      expect(
        r.movedByUser,
        0,
        reason: 'the calendar still shows what the app last wrote',
      );
      final after = (await placements.forTask('rep')).single;
      expect(after.startAt.isAtSameMomentAs(moved.startAt), isTrue);
      expect(after.pinned, isFalse);
      expect(await UserMovesRepository(db).pending(), isEmpty);
      expect((await engine.push(now: now)).updated, 1);
      expect(
        cal.find(after.eventId!)!.start.isAtSameMomentAs(moved.startAt),
        isTrue,
      );
    });

    test('editing only the title of an event is not a move', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await planAndApply();
      await engine.sync(now: now);
      cal.editRemote(
        (await placements.forTask('rep')).single.eventId!,
        title: 'My own title',
      );
      final r = await engine.pull(now: now);
      expect(r.movedByUser, 0);
      expect(await UserMovesRepository(db).pending(), isEmpty);
    });

    test(
      'a move on the calendar wins over a pending move by the app',
      () async {
        await tasks.add('Report dur:1h id:rep', now: now);
        await planAndApply();
        await engine.sync(now: now);
        final p = (await placements.forTask('rep')).single;
        await events.upsertAll([
          EventInput(
            id: 'x',
            calendarId: 'me@example.com',
            startAt: p.startAt,
            endAt: p.endAt,
            title: 'Clash',
          ),
        ], now: now);
        await planAndApply();
        cal.editRemote(
          p.eventId!,
          start: at(24, 15),
          end: at(24, 15).add(p.endAt.difference(p.startAt)),
        );
        final r = await engine.pull(now: now);
        expect(r.movedByUser, 1);
        final won = (await placements.forTask('rep')).single;
        expect(won.startAt.isAtSameMomentAs(at(24, 15)), isTrue);
        expect(won.pinned, isTrue);
        expect(await UserMovesRepository(db).pending(), hasLength(1));
      },
    );

    test(
      'an owned event deleted in Google returns the task to the queue',
      () async {
        await tasks.add('Report dur:1h id:rep', now: now);
        await planAndApply();
        await engine.sync(now: now);
        final p = (await placements.forTask('rep')).single;
        cal.deleteRemote(p.eventId!);
        final r = await engine.pull(now: now);
        expect(r.dropped, 1);
        expect(await placements.forTask('rep'), isEmpty);
        expect((await tasks.queue()).map((t) => t.id), ['rep']);
        expect((await tasks.get('rep'))!.row.status, TaskStatus.open);
      },
    );

    test('a travel event deleted or moved in Google is repaired', () async {
      await tasks.add(
        '(A) Report @work dur:2h due:2026-12-21 id:rep',
        now: now,
      );
      await tasks.add(
        '(B) Gym @health loc:gym dur:1h due:2026-12-21 id:gym',
        now: now,
      );
      await planAndApply();
      await engine.sync(now: now);
      final block = (await travel.blocks()).firstWhere(
        (b) => b.fromKey == 'rep',
      );
      cal.editRemote(block.eventId!, start: at(21, 20), end: at(21, 21));
      await engine.pull(now: now);
      final r = await engine.push(now: now);
      expect(r.updated, 1);
      expect(
        cal.find(block.eventId!)!.start.isAtSameMomentAs(block.startAt),
        isTrue,
      );

      cal.deleteRemote(block.eventId!);
      await engine.pull(now: now);
      expect((await travel.blocks()).where((b) => b.fromKey == 'rep'), isEmpty);
      await planAndApply();
      await engine.push(now: now);
      expect(
        (await travel.blocks()).where((b) => b.fromKey == 'rep').single.eventId,
        isNot(block.eventId),
      );
    });

    test(
      'a write that races with an edit is skipped, then converges',
      () async {
        await tasks.add('Report dur:1h id:rep', now: now);
        await planAndApply();
        await engine.sync(now: now);
        await events.upsertAll([
          EventInput(
            id: 'x',
            calendarId: 'me@example.com',
            startAt: (await placements.forTask('rep')).single.startAt,
            endAt: at(21, 23),
            title: 'Clash',
          ),
        ], now: now);
        await planAndApply();
        cal.failNextUpdateWithPrecondition = 1;
        final skipped = await engine.push(now: now);
        expect(skipped.conflicts, 1);
        expect(skipped.failures, isEmpty);
        final fixed = await engine.sync(now: now);
        expect(fixed.push.failures, isEmpty);
        final p = (await placements.forTask('rep')).single;
        expect(
          cal.find(p.eventId!)!.start.isAtSameMomentAs(p.startAt) || p.pinned,
          isTrue,
        );
      },
    );

    test('a stale etag is detected by the service', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await planAndApply();
      await engine.sync(now: now);
      final p = (await placements.forTask('rep')).single;
      cal.editRemote(p.eventId!, title: 'Renamed by someone');
      await events.upsertAll([
        EventInput(
          id: 'x',
          calendarId: 'me@example.com',
          startAt: p.startAt,
          endAt: p.endAt,
          title: 'Clash',
        ),
      ], now: now);
      await planAndApply();
      final r = await engine.push(now: now);
      expect(r.conflicts, 1, reason: 'the stored etag is behind the calendar');
      await engine.pull(now: now);
      expect((await engine.push(now: now)).conflicts, 0);
    });

    test('an event deleted before the app noticed is created again', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await planAndApply();
      await engine.sync(now: now);
      final p = (await placements.forTask('rep')).single;
      cal.deleteRemote(p.eventId!);
      await events.upsertAll([
        EventInput(
          id: 'x',
          calendarId: 'me@example.com',
          startAt: p.startAt,
          endAt: p.endAt,
          title: 'Clash',
        ),
      ], now: now);
      await planAndApply();
      final r = await engine.push(now: now);
      expect(r.created, 1);
      final np = (await placements.forTask('rep')).single;
      expect(np.eventId, isNot(p.eventId));
      expect(cal.find(np.eventId!), isNotNull);
    });

    test('one event failing to write does not stop the rest', () async {
      await tasks.add('Bad dur:1h id:bad', now: now);
      await tasks.add('Good dur:1h id:good', now: now);
      await planAndApply();
      cal.failInsertTitles.add('Bad');
      final r = await engine.push(now: now);
      expect(r.created, 1);
      expect(r.failures, hasLength(1));
      expect(cal.live('me@example.com').map((e) => e.title), ['Good']);
      cal.failInsertTitles.clear();
      expect((await engine.push(now: now)).created, 1);
    });
  });

  test('after any mix of changes the calendar and the database agree', () async {
    final rng = Random(11);
    for (var i = 0; i < 6; i++) {
      await tasks.add(
        'Task $i @${['work', 'health', 'home'][rng.nextInt(3)]} dur:${[25, 60, 120][rng.nextInt(3)]}m id:t$i',
        now: now,
      );
    }
    for (var round = 0; round < 8; round++) {
      switch (rng.nextInt(5)) {
        case 0:
          await tasks.add('Extra $round dur:50m id:x$round', now: now);
        case 1:
          final live = cal.live('me@example.com');
          if (live.isNotEmpty) {
            cal.deleteRemote(live[rng.nextInt(live.length)].id);
          }
        case 2:
          final owned = cal.live('me@example.com').where(isOwnedByApp).toList();
          if (owned.isNotEmpty) {
            final e = owned[rng.nextInt(owned.length)];
            if (e.privateProps[kindProp] == 'task') {
              cal.editRemote(
                e.id,
                start: e.start.add(const Duration(hours: 2)),
                end: e.end.add(const Duration(hours: 2)),
              );
            }
          }
        case 3:
          cal.addRemote(
            'primary',
            start: at(21 + rng.nextInt(4), 9 + rng.nextInt(6)),
            end: at(21 + rng.nextInt(4), 16),
            title: 'M$round',
          );
        case 4:
          final open = await tasks.open();
          if (open.length > 3) {
            await tasks.delete(open[rng.nextInt(open.length)].id);
          }
      }
      await engine.pull(now: now);
      await planAndApply();
      final r = await engine.push(now: now);
      expect(r.failures, isEmpty, reason: 'round $round');
    }
    await engine.pull(now: now);
    final rows = await placements.onCalendar();
    for (final p in rows) {
      expect(
        p.eventId,
        isNotNull,
        reason: 'placement ${p.taskId} has an event',
      );
      final e = cal.find(p.eventId!);
      expect(e, isNotNull, reason: 'event ${p.eventId} exists');
      expect(
        e!.start.isAtSameMomentAs(p.startAt) && e.end.isAtSameMomentAs(p.endAt),
        isTrue,
        reason: '${p.taskId} times agree',
      );
    }
    final referenced = {
      for (final p in rows) p.eventId,
      for (final b in await travel.blocks()) b.eventId,
    };
    for (final e in cal.live('me@example.com').where(isOwnedByApp)) {
      expect(
        referenced,
        contains(e.id),
        reason: 'owned event ${e.title} belongs to something',
      );
    }
  });
}

/// A gateway whose first listing of one calendar fails.
class _FailingOnce implements CalendarGateway {
  _FailingOnce(this.inner, this.calendarId);

  final CalendarGateway inner;
  final String calendarId;
  bool failed = false;

  @override
  Future<List<RemoteCalendar>> calendars() => inner.calendars();

  @override
  Future<EventPage> list(
    String id, {
    String? syncToken,
    DateTime? timeMin,
    DateTime? timeMax,
    String? pageToken,
  }) {
    if (id == calendarId && !failed) {
      failed = true;
      throw const CalendarException(503, 'try later');
    }
    return inner.list(
      id,
      syncToken: syncToken,
      timeMin: timeMin,
      timeMax: timeMax,
      pageToken: pageToken,
    );
  }

  @override
  Future<RemoteEvent> insert(String c, EventDraft d) => inner.insert(c, d);

  @override
  Future<RemoteEvent> update(
    String c,
    String id,
    EventDraft d, {
    String? ifMatchEtag,
  }) => inner.update(c, id, d, ifMatchEtag: ifMatchEtag);

  @override
  Future<void> delete(String c, String id) => inner.delete(c, id);
}
