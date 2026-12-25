/// The Sequencer database.
library;

import 'package:drift/drift.dart';
import 'package:sqlite3/common.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [
  Tasks,
  TaskTags,
  Placements,
  CalendarEvents,
  TravelBlocks,
  TravelCache,
  TravelRules,
  Places,
  PlaceContexts,
  SyncStates,
  Decisions,
  ScorerStates,
  AppSettings,
  UserMoves,
  FeedbackAsks,
  AppState,
])
class SequencerDatabase extends _$SequencerDatabase {
  SequencerDatabase(super.e);

  /// Settings every connection needs. Pass it as `setup:` when opening the
  /// database, for example `NativeDatabase(file, setup: SequencerDatabase.configure)`.
  ///
  /// SQLite ignores foreign keys unless they are switched on for each
  /// connection, and the switch only works outside a transaction.
  static void configure(CommonDatabase raw) {
    raw.execute('PRAGMA foreign_keys = ON');
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (details) async {
          final on = await customSelect('PRAGMA foreign_keys').getSingle();
          if (on.data.values.first != 1) {
            throw StateError(
              'Foreign keys are off. Open the database with setup: SequencerDatabase.configure.',
            );
          }
        },
      );
}
