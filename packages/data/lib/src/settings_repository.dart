/// Storing the settings document and keeping the places table in step.
library;

import 'package:drift/drift.dart';
import 'package:sequencer_core/sequencer_core.dart';

import 'database.dart';
import 'places_repository.dart';

/// Loads and saves the settings TOML document.
class SettingsRepository {
  SettingsRepository(this._db) : _places = PlacesRepository(_db);

  final SequencerDatabase _db;
  final PlacesRepository _places;

  /// The stored settings, or the defaults when nothing has been saved. Bad
  /// values come back as warnings and are replaced by defaults.
  Future<SettingsResult> load() async {
    final row = await (_db.select(
      _db.appSettings,
    )..where((s) => s.id.equals(1))).getSingleOrNull();
    return row == null
        ? SettingsResult(Settings.defaults(), const [])
        : parseSettings(row.toml);
  }

  /// The stored TOML text, for export. Null before the first save.
  Future<String?> exportToml() async => (await (_db.select(
    _db.appSettings,
  )..where((s) => s.id.equals(1))).getSingleOrNull())?.toml;

  /// Saves [settings] and makes the places table match their places: new
  /// places are added, listed ones updated, and ones no longer listed removed.
  Future<void> save(Settings settings, {required DateTime now}) =>
      _db.transaction(() async {
        await _db
            .into(_db.appSettings)
            .insertOnConflictUpdate(
              AppSettingsCompanion.insert(
                id: const Value(1),
                toml: settingsToToml(settings),
                version: settingsVersion,
                updatedAt: now.toUtc(),
              ),
            );
        final listed = {for (final p in settings.places) p.name};
        for (final existing in await _places.all()) {
          if (!listed.contains(existing.name)) {
            await _places.delete(existing.name);
          }
        }
        for (final p in settings.places) {
          final old = await _places.byName(p.name);
          final sameAddress = old != null && old.row.address == p.address;
          await _places.save(
            p.name,
            p.address,
            lat: sameAddress ? old.row.lat : null,
            lng: sameAddress ? old.row.lng : null,
            contexts: p.contexts,
          );
        }
      });

  /// Imports TOML text. Returns the result without saving when the text is
  /// not valid TOML, so a bad file never replaces good settings.
  Future<SettingsResult> import(String toml, {required DateTime now}) async {
    final result = parseSettings(toml);
    if (result.error == null) await save(result.settings, now: now);
    return result;
  }
}
