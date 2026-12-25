import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:test/test.dart';

import 'sqlite_setup.dart';

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SequencerDatabase db;
  late SettingsRepository settingsRepo;
  late PlanningService service;
  late LearningService learning;
  final start = DateTime.utc(2026, 12, 21, 6);
  final n = featureNames.length;
  final shipped = LinearScorer(
    weights: List.filled(n, 0.0),
    mean: List.filled(n, 0.0),
    std: List.filled(n, 1.0),
  ).toJson();

  DateTime tick = start;
  DateTime next([Duration by = const Duration(minutes: 1)]) =>
      tick = tick.add(by);

  Settings base() => Settings.defaults().copyWith(
    places: const [
      PlaceSetting(name: 'Home', address: '1 Home St', contexts: ['home']),
    ],
  );

  PlanningService makeService() => PlanningService(
    db,
    zone: const FixedOffsetZone(Duration.zero),
    shippedWeightsJson: shipped,
    random: Random(2),
  );

  Future<void> reject([
    int times = 1,
    Duration by = const Duration(minutes: 1),
  ]) async {
    for (var i = 0; i < times; i++) {
      await (await PreviewSession.start(
        service,
        learning,
        now: next(by),
      )).discard();
    }
  }

  Future<void> accept([int times = 1]) async {
    for (var i = 0; i < times; i++) {
      final s = await PreviewSession.start(service, learning, now: next());
      await s.apply();
      final tasks = TasksRepository(db);
      for (final t in await tasks.open()) {
        await tasks.complete(t.id, tick);
      }
      await tasks.add('One more $i dur:25m', now: tick);
    }
  }

  Future<ChooserUsed> chooserAt(DateTime t) async =>
      (await service.plan(now: t)).chooser;

  setUp(() async {
    tick = start;
    db = SequencerDatabase(
      NativeDatabase.memory(setup: SequencerDatabase.configure),
    );
    settingsRepo = SettingsRepository(db);
    service = makeService();
    learning = LearningService(
      db,
      shippedWeightsJson: shipped,
      random: Random(3),
    );
    await settingsRepo.save(base(), now: start);
    await TasksRepository(
      db,
      random: Random(1),
    ).add('One dur:1h id:one', now: start);
  });

  tearDown(() => db.close());

  test(
    'before any rejections the model is on and nothing is counted',
    () async {
      final g = await service.gateStatus(next());
      expect(
        (g.switchedOff, g.retryDue, g.total, g.rejected),
        (false, false, 0, 0),
      );
      expect(g.retryAt, isNull);
      expect(g.since, isNull);
    },
  );

  test('rejecting most of a window switches the model off, and the status says why and when it comes back', () async {
    await reject(10);
    final now = next();
    final g = await service.gateStatus(now);
    expect((g.switchedOff, g.rejected, g.total), (true, 10, 10));
    expect(
      g.retryAt!.isAtSameMomentAs(
        start.add(const Duration(minutes: 10, days: 14)),
      ),
      isTrue,
    );
    expect(await chooserAt(now), ChooserUsed.algorithmAfterRejections);
  });

  test('try the model again gives it a fresh window, so old rejections stop counting', () async {
    await reject(10);
    await service.tryModelAgain(next());
    expect(await chooserAt(next()), ChooserUsed.model);
    expect((await service.gateStatus(next())).total, 0);

    await reject(9);
    expect(
      await chooserAt(next()),
      ChooserUsed.model,
      reason: 'nine fresh rejections are not a full window',
    );
    await reject(1);
    expect(
      await chooserAt(next()),
      ChooserUsed.algorithmAfterRejections,
      reason: 'ten fresh rejections switch it off again',
    );
  });

  test(
    'a fresh start is not undone by the one proposal made afterwards',
    () async {
      await reject(10);
      await service.tryModelAgain(next());
      await accept(1);
      final g = await service.gateStatus(next());
      expect(
        (g.total, g.rejected),
        (1, 0),
        reason: 'the ten old rejections are not mixed back in',
      );
      expect(g.switchedOff, isFalse);
    },
  );

  test(
    'a model that earns acceptance during its second chance stays on',
    () async {
      await reject(10);
      await service.tryModelAgain(next());
      await accept(10);
      expect(await chooserAt(next()), ChooserUsed.model);
      final g = await service.gateStatus(next());
      expect((g.total, g.rejected), (10, 0));
    },
  );

  test('left alone, the model is tried again after the quiet period', () async {
    await reject(10);
    final lastDecision = tick;
    expect(
      await chooserAt(lastDecision.add(const Duration(days: 13))),
      ChooserUsed.algorithmAfterRejections,
    );
    final later = lastDecision.add(const Duration(days: 14, minutes: 1));
    final g = await service.gateStatus(later);
    expect((g.switchedOff, g.retryDue), (false, true));
    expect(
      await chooserAt(later),
      ChooserUsed.model,
      reason: 'the retry starts at the next plan',
    );
    expect(
      (await service.gateStatus(later.add(const Duration(minutes: 1)))).total,
      0,
      reason: 'with a fresh window',
    );
    expect(
      await chooserAt(later.add(const Duration(hours: 5))),
      ChooserUsed.model,
    );
  });

  test('a failed second chance waits another quiet period, counted from its own last decision', () async {
    await reject(10);
    final retryAt = tick.add(const Duration(days: 14, minutes: 1));
    expect(await chooserAt(retryAt), ChooserUsed.model);
    tick = retryAt;
    await reject(10);
    final second = tick;
    expect(
      await chooserAt(second.add(const Duration(minutes: 1))),
      ChooserUsed.algorithmAfterRejections,
    );
    expect(
      await chooserAt(second.add(const Duration(days: 13))),
      ChooserUsed.algorithmAfterRejections,
    );
    expect(
      await chooserAt(second.add(const Duration(days: 14, minutes: 1))),
      ChooserUsed.model,
    );
  });

  test(
    'a retry period of zero means only the user can bring the model back',
    () async {
      await settingsRepo.save(
        base().copyWith(retryModelAfterDays: 0),
        now: start,
      );
      await reject(10);
      final g = await service.gateStatus(tick.add(const Duration(days: 400)));
      expect((g.switchedOff, g.retryAt), (true, null));
      expect(
        await chooserAt(tick.add(const Duration(days: 400))),
        ChooserUsed.algorithmAfterRejections,
      );
      await service.tryModelAgain(tick.add(const Duration(days: 400)));
      expect(
        await chooserAt(tick.add(const Duration(days: 401))),
        ChooserUsed.model,
      );
    },
  );

  test('the fresh start survives closing the app', () async {
    await reject(10);
    await service.tryModelAgain(next());
    final reopened = makeService();
    expect((await reopened.plan(now: next())).chooser, ChooserUsed.model);
    expect((await reopened.gateStatus(next())).since, isNotNull);
  });

  test('the switch can be turned off, and algorithm mode ignores it', () async {
    await reject(10);
    await settingsRepo.save(
      base().copyWith(switchBackOnRejection: false),
      now: start,
    );
    expect((await service.gateStatus(next())).switchedOff, isFalse);
    expect(await chooserAt(next()), ChooserUsed.model);
    await settingsRepo.save(
      base().copyWith(mode: SchedulerMode.algorithm),
      now: start,
    );
    expect(await chooserAt(next()), ChooserUsed.algorithm);
  });

  test(
    'times the user chose and answers to questions never trip the switch',
    () async {
      final d = DecisionsRepository(db);
      for (var i = 0; i < 30; i++) {
        await d.log(
          proposalId: 'e$i',
          candidates: [
            [1.0],
          ],
          accepted: true,
          mode: i.isEven ? 'edit' : 'feedback',
          now: next(),
        );
      }
      final g = await service.gateStatus(next());
      expect(g.total, 0);
      expect(g.switchedOff, isFalse);
    },
  );
}
