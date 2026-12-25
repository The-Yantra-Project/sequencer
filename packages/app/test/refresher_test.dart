import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';
import 'package:test/test.dart';

import 'sqlite_setup.dart';

/// A map service that answers from a table, and keeps a record of what it was asked.
class FakeMap implements MapService {
  final Map<String, GeoPoint> known = {};
  final List<String> geocoded = [];
  final List<(int, int)> matrices = [];
  final Set<(int, int)> noRoute = {};
  double seconds = 1500;
  TravelProviderException? failGeocode;
  TravelProviderException? failMatrixAfter;
  int matrixCalls = 0;

  @override
  String get name => 'fake';

  @override
  bool supports(int mode) => mode != 1;

  @override
  Future<GeoPoint?> geocode(String address) async {
    geocoded.add(address);
    if (failGeocode != null) throw failGeocode!;
    return known[address];
  }

  @override
  Future<List<List<TravelEstimate?>>> matrix(
    List<GeoPoint> points,
    int mode,
  ) async {
    matrixCalls++;
    matrices.add((mode, points.length));
    if (failMatrixAfter != null && matrixCalls > 1) throw failMatrixAfter!;
    return [
      for (var i = 0; i < points.length; i++)
        [
          for (var j = 0; j < points.length; j++)
            noRoute.contains((i, j))
                ? null
                : TravelEstimate(
                    seconds: i == j ? 0 : seconds + 60.0 * mode,
                    meters: 1000.0 * (i + j + 1),
                  ),
        ],
    ];
  }
}

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SequencerDatabase db;
  late FakeMap map;
  late TravelRefresher refresher;
  late TravelRepository travel;
  late PlacesRepository places;
  final now = DateTime.utc(2026, 12, 21, 6);

  Settings withPlaces(List<PlaceSetting> p) =>
      Settings.defaults().copyWith(places: p);

  Future<Settings> save(List<PlaceSetting> p) async {
    final s = withPlaces(p);
    await SettingsRepository(db).save(s, now: now);
    return s;
  }

  const home = PlaceSetting(
    name: 'Home',
    address: '1 Home St',
    contexts: ['home'],
  );
  const office = PlaceSetting(
    name: 'Office',
    address: '2 Work Rd',
    contexts: ['work'],
  );
  const gym = PlaceSetting(
    name: 'Gym',
    address: '3 Gym Ln',
    contexts: ['health'],
  );

  setUp(() {
    db = SequencerDatabase(
      NativeDatabase.memory(setup: SequencerDatabase.configure),
    );
    map = FakeMap()
      ..known.addAll({
        '1 Home St': const GeoPoint(53.8, -1.55),
        '2 Work Rd': const GeoPoint(53.79, -1.54),
        '3 Gym Ln': const GeoPoint(53.81, -1.56),
      });
    refresher = TravelRefresher(db);
    travel = TravelRepository(db);
    places = PlacesRepository(db);
  });

  tearDown(() => db.close());

  test(
    'places get coordinates once, and travel times are stored for every pair',
    () async {
      final s = await save([home, office, gym]);
      final r = await refresher.refresh(
        provider: map,
        settings: s,
        modes: [0],
        now: now,
      );
      expect(r.located, 3);
      expect(r.fetched, 6);
      expect(r.complete, isTrue);
      expect((await places.byName('Office'))!.row.lat, 53.79);
      expect(map.matrices, [(0, 3)]);

      final ids = {for (final p in await places.all()) p.name: p.id};
      final fresh = await travel.fresh(
        maxAge: const Duration(days: 7),
        now: now,
      );
      expect(fresh.length, 6);
      final row =
          fresh[TravelRepository.cacheKey(
            ids['Home']!,
            ids['Office']!,
            0,
            'any',
          )]!;
      expect((row.minutes, row.provider), (25, 'fake'));
      expect(row.meters, 2000, reason: 'the distance in metres is kept');
      expect(
        fresh.containsKey(
          TravelRepository.cacheKey(ids['Home']!, ids['Home']!, 0, 'any'),
        ),
        isFalse,
      );
    },
  );

  test(
    'a second refresh asks for nothing, unless forced or the times are old',
    () async {
      final s = await save([home, office]);
      await refresher.refresh(provider: map, settings: s, modes: [0], now: now);
      map.geocoded.clear();
      map.matrices.clear();
      final again = await refresher.refresh(
        provider: map,
        settings: s,
        modes: [0],
        now: now.add(const Duration(days: 3)),
      );
      expect((again.located, again.fetched), (0, 0));
      expect(map.geocoded, isEmpty);
      expect(map.matrices, isEmpty);

      await refresher.refresh(
        provider: map,
        settings: s,
        modes: [0],
        now: now.add(const Duration(days: 3)),
        force: true,
      );
      expect(map.matrices, hasLength(1));
      map.matrices.clear();
      await refresher.refresh(
        provider: map,
        settings: s,
        modes: [0],
        now: now.add(const Duration(days: 9)),
      );
      expect(
        map.matrices,
        isEmpty,
        reason: 'the forced refresh on day 3 is only 6 days old',
      );
      await refresher.refresh(
        provider: map,
        settings: s,
        modes: [0],
        now: now.add(const Duration(days: 11)),
      );
      expect(map.matrices, hasLength(1), reason: 'now it is older than a week');
    },
  );

  test('each way of travelling is asked for once, and public transport is left to estimates', () async {
    final s = await save([home, office]);
    final r = await refresher.refresh(
      provider: map,
      settings: s,
      modes: [0, 1, 2, 3, 0],
      now: now,
    );
    expect(map.matrices, [(0, 2), (2, 2), (3, 2)]);
    expect(r.unsupported, [1]);
    expect(r.fetched, 6);
    final minutes = {
      for (final e in (await travel.fresh(
        maxAge: const Duration(days: 1),
        now: now,
      )).entries)
        e.key: e.value.minutes,
    };
    expect(minutes.values.toSet(), {
      25,
      27,
      28,
    }, reason: 'drive, walk and bike differ in this fake');
  });

  test(
    'places without an address, or that the map does not know, are reported',
    () async {
      final s = await save([
        home,
        const PlaceSetting(name: 'Cabin'),
        const PlaceSetting(name: 'Mystery', address: 'Nowhere 1'),
        office,
      ]);
      final r = await refresher.refresh(
        provider: map,
        settings: s,
        modes: [0],
        now: now,
      );
      expect(r.noAddress, ['Cabin']);
      expect(r.notFound, ['Mystery']);
      expect(r.complete, isFalse);
      expect(r.fetched, 2, reason: 'Home and Office still get theirs');
      expect(map.matrices, [(0, 2)]);
    },
  );

  test('with fewer than two located places nothing is fetched', () async {
    final s = await save([home]);
    final r = await refresher.refresh(
      provider: map,
      settings: s,
      modes: [0],
      now: now,
    );
    expect(r.located, 1);
    expect(map.matrices, isEmpty);
  });

  test('a trip with no route is counted and not stored', () async {
    final s = await save([home, office]);
    map.noRoute.add((0, 1));
    final r = await refresher.refresh(
      provider: map,
      settings: s,
      modes: [0],
      now: now,
    );
    expect((r.fetched, r.unroutable), (1, 1));
    expect(
      (await travel.fresh(maxAge: const Duration(days: 1), now: now)).length,
      1,
    );
  });

  test('when the map service fails, what was found before is kept and the reason is given', () async {
    final s = await save([home, office]);
    map.failMatrixAfter = const TravelProviderException(
      'The routing server asked us to slow down.',
    );
    final r = await refresher.refresh(
      provider: map,
      settings: s,
      modes: [0, 2],
      now: now,
    );
    expect(r.error, 'The routing server asked us to slow down.');
    expect(r.fetched, 2, reason: 'driving was stored before walking failed');
    expect((await places.byName('Home'))!.row.lat, isNotNull);

    final g = FakeMap()
      ..failGeocode = const TravelProviderException(
        'Could not reach the address search server.',
      );
    final r2 = await TravelRefresher(db).refresh(
      provider: g,
      settings: await save([
        home,
        office,
        const PlaceSetting(name: 'New', address: 'New St'),
      ]),
      modes: [0],
      now: now,
    );
    expect(r2.error, 'Could not reach the address search server.');
  });

  test('moving a place forgets the times to and from it', () async {
    var s = await save([home, office, gym]);
    await refresher.refresh(provider: map, settings: s, modes: [0], now: now);
    expect(
      (await travel.fresh(maxAge: const Duration(days: 1), now: now)).length,
      6,
    );
    map.known['9 New Rd'] = const GeoPoint(53.7, -1.5);
    map.seconds = 3000;
    s = await save([
      home,
      office,
      const PlaceSetting(
        name: 'Gym',
        address: '9 New Rd',
        contexts: ['health'],
      ),
    ]);
    expect(
      (await places.byName('Gym'))!.row.lat,
      isNull,
      reason: 'a new address needs finding again',
    );
    final r = await refresher.refresh(
      provider: map,
      settings: s,
      modes: [0],
      now: now,
    );
    expect(r.located, 1);
    final fresh = await travel.fresh(maxAge: const Duration(days: 1), now: now);
    expect(
      fresh.values.every((e) => e.minutes == 50),
      isTrue,
      reason: 'every trip was asked for again, none is left from before',
    );
  });

  test(
    'planning then uses the real time and says where it came from',
    () async {
      final s = await save([home, office]);
      await refresher.refresh(provider: map, settings: s, modes: [0], now: now);
      final tasks = TasksRepository(db);
      await tasks.add(
        '(A) Report @work by:drive dur:1h due:2026-12-21 id:rep',
        now: now,
      );
      await tasks.add(
        '(B) Cook @home by:drive dur:1h due:2026-12-21 id:cook',
        now: now,
      );
      final service = PlanningService(
        db,
        zone: const FixedOffsetZone(Duration.zero),
      );
      final plan = await service.plan(now: now);
      expect(
        plan.travel,
        hasLength(2),
        reason: 'from home to the report, and from the report to the cook',
      );
      for (final t in plan.travel) {
        expect(t.minutes, 25);
        expect(t.source, TravelSource.provider);
        expect(t.mode, 0);
        expect(
          t.end.difference(t.start),
          const Duration(minutes: 30),
          reason: 'rounded up to whole 30 minute slots',
        );
      }
    },
  );
}
