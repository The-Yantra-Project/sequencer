/// Table definitions. Times are stored in UTC.
library;

import 'package:drift/drift.dart';

enum TaskStatus { open, done }

enum PlacementState { proposed, scheduled, done, missed }

enum Ownership { protected, owned }

enum TravelSourceKind { provider, estimate, fixed }

enum TravelPolicyKind { full, fixed, none }

/// One todo.txt line. [line] is the source of truth; the other columns are
/// derived from it so tasks can be queried without parsing.
@DataClassName('TaskRow')
class Tasks extends Table {
  TextColumn get id => text()();
  TextColumn get line => text()();
  TextColumn get status =>
      textEnum<TaskStatus>().withDefault(Constant(TaskStatus.open.name))();
  TextColumn get priority => text().nullable()();
  TextColumn get due => text().nullable()();
  IntColumn get durationMin => integer().nullable()();
  IntColumn get winStartMin => integer().nullable()();
  IntColumn get winEndMin => integer().nullable()();
  TextColumn get place => text().nullable()();
  IntColumn get travelMode => integer().nullable()();
  BoolColumn get splittable => boolean().nullable()();
  BoolColumn get owned => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Projects and contexts of a task, one row each.
@DataClassName('TaskTagRow')
class TaskTags extends Table {
  TextColumn get taskId => text().customConstraint(
    'NOT NULL REFERENCES tasks (id) ON DELETE CASCADE',
  )();
  TextColumn get kind => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {taskId, kind, value};
}

/// A block of time given to a task. A long task has several rows.
@DataClassName('PlacementRow')
@TableIndex(name: 'placements_task', columns: {#taskId})
@TableIndex(name: 'placements_start', columns: {#startAt})
class Placements extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get taskId => text().customConstraint(
    'NOT NULL REFERENCES tasks (id) ON DELETE CASCADE',
  )();
  IntColumn get chunkIdx => integer()();
  IntColumn get chunkCount => integer()();
  DateTimeColumn get startAt => dateTime()();
  DateTimeColumn get endAt => dateTime()();
  IntColumn get slots => integer()();
  TextColumn get state => textEnum<PlacementState>()();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  TextColumn get eventId => text().nullable()();
}

/// A calendar event read from Google.
@DataClassName('EventRow')
@TableIndex(name: 'events_start', columns: {#startAt})
class CalendarEvents extends Table {
  TextColumn get id => text()();
  TextColumn get calendarId => text()();
  DateTimeColumn get startAt => dateTime()();
  DateTimeColumn get endAt => dateTime()();
  TextColumn get title => text()();
  TextColumn get location => text().nullable()();
  TextColumn get ownership => textEnum<Ownership>()();
  TextColumn get etag => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get taskId => text().nullable()();

  /// A fingerprint of the content the app last wrote to this event. The app
  /// writes an owned event again only when its fingerprint changes.
  TextColumn get contentSig => text().nullable()();

  @override
  Set<Column> get primaryKey => {id, calendarId};
}

/// A trip between two items, written to the calendar as an event.
@DataClassName('TravelBlockRow')
class TravelBlocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get fromKey => text()();
  TextColumn get toKey => text()();
  DateTimeColumn get startAt => dateTime()();
  DateTimeColumn get endAt => dateTime()();
  IntColumn get mode => integer()();
  IntColumn get minutes => integer()();
  TextColumn get source => textEnum<TravelSourceKind>()();
  TextColumn get eventId => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {fromKey, toKey},
  ];
}

/// A fetched travel time, reused until it is too old.
@DataClassName('TravelCacheRow')
class TravelCache extends Table {
  TextColumn get key => text()();
  TextColumn get provider => text()();
  IntColumn get minutes => integer()();
  IntColumn get meters => integer().nullable()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The user's answer for a long trip between two places.
@DataClassName('TravelRuleRow')
class TravelRules extends Table {
  IntColumn get fromPlace => integer()();
  IntColumn get toPlace => integer()();
  IntColumn get mode => integer()();
  TextColumn get policy => textEnum<TravelPolicyKind>()();
  IntColumn get fixedMinutes => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {fromPlace, toPlace, mode};
}

@DataClassName('PlaceRow')
class Places extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().unique()();
  TextColumn get address => text()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
}

/// The contexts a place is the default for.
@DataClassName('PlaceContextRow')
class PlaceContexts extends Table {
  IntColumn get placeId => integer().customConstraint(
    'NOT NULL REFERENCES places (id) ON DELETE CASCADE',
  )();
  TextColumn get context => text()();

  @override
  Set<Column> get primaryKey => {placeId, context};
}

@DataClassName('SyncStateRow')
class SyncStates extends Table {
  TextColumn get calendarId => text()();
  TextColumn get syncToken => text().nullable()();
  DateTimeColumn get lastSyncAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {calendarId};
}

/// What the scorer was shown and what the user did, for on-device learning.
/// [candidatesJson] holds the feature rows with the chosen one first.
@DataClassName('DecisionRow')
@TableIndex(name: 'decisions_created', columns: {#createdAt})
class Decisions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get proposalId => text()();
  TextColumn get taskId => text().nullable()();
  TextColumn get candidatesJson => text()();
  BoolColumn get accepted => boolean()();
  TextColumn get mode => text()();
  DateTimeColumn get createdAt => dateTime()();
}

/// The single row holding the learned scorer weights.
@DataClassName('ScorerStateRow')
class ScorerStates extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get weightsJson => text()();
  IntColumn get decisionsSeen => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// The settings document: TOML text, kept as one row.
@DataClassName('AppSettingsRow')
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get toml => text()();
  IntColumn get version => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A time the user chose themselves: a block dragged to a new time in the
/// calendar, or an event they wrote that the app adopted as a task. It is
/// the strongest hint of what they wanted, so the scorer learns from it.
@DataClassName('UserMoveRow')
@TableIndex(name: 'user_moves_pending', columns: {#learnedAt})
class UserMoves extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get taskId => text()();
  IntColumn get chunkIdx => integer()();
  DateTimeColumn get fromStart => dateTime().nullable()();
  DateTimeColumn get toStart => dateTime()();
  DateTimeColumn get toEnd => dateTime()();
  IntColumn get slots => integer()();
  TextColumn get source => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get learnedAt => dateTime().nullable()();
}

/// A question asked after the user rejected a choice, and what came of it.
@DataClassName('FeedbackAskRow')
class FeedbackAsks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get taskId => text()();
  DateTimeColumn get askedAt => dateTime()();
  DateTimeColumn get answeredAt => dateTime().nullable()();

  /// True when the user picked one of the offered times.
  BoolColumn get picked => boolean().nullable()();
}

/// Small per-device facts that are not settings, such as when the model was
/// last given a fresh start.
@DataClassName('AppStateRow')
class AppState extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
