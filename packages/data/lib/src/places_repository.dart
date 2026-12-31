/// Storing named places and the contexts they default for.
library;

import 'package:drift/drift.dart';

import 'database.dart';

class StoredPlace {
  const StoredPlace(this.row, this.contexts);

  final PlaceRow row;
  final List<String> contexts;

  int get id => row.id;
  String get name => row.name;
}

class PlacesRepository {
  PlacesRepository(this._db);

  final SequencerDatabase _db;

  /// Adds a place, or updates the one with the same name.
  Future<StoredPlace> save(
    String name,
    String address, {
    double? lat,
    double? lng,
    Iterable<String> contexts = const [],
  }) async {
    await _db.transaction(() async {
      final existing = await (_db.select(
        _db.places,
      )..where((p) => p.name.equals(name))).getSingleOrNull();
      final int id;
      if (existing == null) {
        id = await _db
            .into(_db.places)
            .insert(
              PlacesCompanion.insert(
                name: name,
                address: address,
                lat: Value(lat),
                lng: Value(lng),
              ),
            );
      } else {
        id = existing.id;
        await (_db.update(_db.places)..where((p) => p.id.equals(id))).write(
          PlacesCompanion(
            address: Value(address),
            lat: Value(lat),
            lng: Value(lng),
          ),
        );
      }
      await (_db.delete(
        _db.placeContexts,
      )..where((c) => c.placeId.equals(id))).go();
      for (final c in contexts.map((c) => c.toLowerCase()).toSet()) {
        await _db
            .into(_db.placeContexts)
            .insert(PlaceContextsCompanion.insert(placeId: id, context: c));
      }
    });
    return (await byName(name))!;
  }

  /// Records where a place is on the map.
  Future<void> setCoordinates(String name, double lat, double lng) =>
      (_db.update(_db.places)..where((p) => p.name.equals(name))).write(
        PlacesCompanion(lat: Value(lat), lng: Value(lng)),
      );

  Future<StoredPlace?> byName(String name) async =>
      (await all()).where((p) => p.name == name).firstOrNull;

  /// Every place, in the order they were added.
  Future<List<StoredPlace>> all() async {
    final places = await (_db.select(
      _db.places,
    )..orderBy([(p) => OrderingTerm.asc(p.id)])).get();
    final contexts = await _db.select(_db.placeContexts).get();
    return [
      for (final p in places)
        StoredPlace(
          p,
          [
            for (final c in contexts)
              if (c.placeId == p.id) c.context,
          ]..sort(),
        ),
    ];
  }

  /// The place a context defaults to, or null.
  Future<StoredPlace?> defaultFor(String context) async => (await all())
      .where((p) => p.contexts.contains(context.toLowerCase()))
      .firstOrNull;

  Future<void> delete(String name) =>
      (_db.delete(_db.places)..where((p) => p.name.equals(name))).go();
}
