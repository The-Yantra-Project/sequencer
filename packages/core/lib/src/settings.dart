/// User settings: a typed model with defaults, validation and TOML.
library;

import 'package:toml/toml.dart';

import 'sim.dart';
import 'slot_rules.dart';
import 'todo_mapping.dart';
import 'todotxt.dart';
import 'travel.dart';

const int settingsVersion = 1;

enum SchedulerMode { algorithm, decisionModel }

enum TravelProvider { google, osm, off }

/// Something wrong with a setting that was replaced by its default.
class SettingsWarning {
  const SettingsWarning(this.path, this.message);

  final String path;
  final String message;

  @override
  String toString() => '$path: $message';
}

const List<String> _dayNames = [
  'mon',
  'tue',
  'wed',
  'thu',
  'fri',
  'sat',
  'sun',
];

/// Parses `daily`, `weekdays`, `weekends`, or a comma list of day names and
/// ranges such as `mon-fri` or `sat,sun`, into days numbered 1 (Monday) to 7.
Set<int>? parseDays(String text) {
  final s = text.trim().toLowerCase();
  if (s == 'daily') return {1, 2, 3, 4, 5, 6, 7};
  if (s == 'weekdays') return {1, 2, 3, 4, 5};
  if (s == 'weekends') return {6, 7};
  final out = <int>{};
  for (final part in s.split(',')) {
    final p = part.trim();
    if (p.isEmpty) return null;
    final range = p
        .split('-')
        .map((e) => _dayNames.indexOf(e.trim()) + 1)
        .toList();
    if (range.length == 1 && range[0] > 0) {
      out.add(range[0]);
    } else if (range.length == 2 && range[0] > 0 && range[1] > 0) {
      var d = range[0];
      out.add(d);
      while (d != range[1]) {
        d = d % 7 + 1;
        out.add(d);
      }
    } else {
      return null;
    }
  }
  return out.isEmpty ? null : out;
}

/// The shortest text that [parseDays] reads back to the same days.
String formatDays(Set<int> days) {
  if (days.length == 7) return 'daily';
  if (days.length == 5 && days.containsAll([1, 2, 3, 4, 5])) return 'mon-fri';
  final sorted = days.toList()..sort();
  final parts = <String>[];
  var i = 0;
  while (i < sorted.length) {
    var j = i;
    while (j + 1 < sorted.length && sorted[j + 1] == sorted[j] + 1) {
      j++;
    }
    if (j - i >= 2) {
      parts.add('${_dayNames[sorted[i] - 1]}-${_dayNames[sorted[j] - 1]}');
    } else {
      for (var k = i; k <= j; k++) {
        parts.add(_dayNames[sorted[k] - 1]);
      }
    }
    i = j + 1;
  }
  return parts.join(',');
}

/// Reads `HH:MM` (24 hour) as minutes after midnight, or null.
int? parseClock(String s) => _parseClock(s);

/// Writes minutes after midnight as `HH:MM`.
String formatClock(int minutes) => _clock(minutes);

int? _parseClock(String s) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(s.trim());
  if (m == null) return null;
  final h = int.parse(m[1]!);
  final min = int.parse(m[2]!);
  return h < 24 && min < 60 ? h * 60 + min : null;
}

String _clock(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

class PlaceSetting {
  const PlaceSetting({
    required this.name,
    this.address = '',
    this.contexts = const [],
    this.extra = const {},
  });

  final String name;
  final String address;
  final List<String> contexts;
  final Map<String, Object?> extra;
}

/// Everything a user can configure.
class Settings {
  const Settings({
    this.timeZone = 'device',
    this.weekStart = 'monday',
    this.bufferMin = 0,
    this.maxChunksPerDay = 2,
    this.mode = SchedulerMode.decisionModel,
    this.learn = true,
    this.switchBackOnRejection = true,
    this.rejectionLimit = 0.6,
    this.rejectionWindow = 10,
    this.retryModelAfterDays = 14,
    this.askFeedback = true,
    this.maxQuestionsPerWeek = 3,
    this.slots = const [],
    this.travelProvider = TravelProvider.osm,
    this.defaultTravelMode = 0,
    this.askOverMin = 90,
    this.osmRoutingUrl = '',
    this.osmGeocodingUrl = '',
    this.places = const [],
    this.calendarsRead = const ['*'],
    this.calendarWrite = 'primary',
    this.syncIntervalMin = 15,
    this.contextKinds = const {},
    this.extra = const {},
  });

  /// The settings a new install starts with.
  factory Settings.defaults() => const Settings(
    slots: [
      TimeSlot(
        name: 'Sleep',
        startMin: 23 * 60,
        endMin: 7 * 60,
        days: {1, 2, 3, 4, 5, 6, 7},
        rule: SlotRule.blocked,
        severity: Severity.hard,
      ),
      TimeSlot(
        name: 'Office hours',
        startMin: 9 * 60,
        endMin: 17 * 60,
        days: {1, 2, 3, 4, 5},
        rule: SlotRule.context,
        contexts: ['work', 'admin'],
      ),
    ],
    places: [
      PlaceSetting(name: 'Home', contexts: ['home']),
    ],
    contextKinds: {
      'deep': 'deep',
      'admin': 'admin',
      'health': 'health',
      'errand': 'errand',
    },
  );

  final String timeZone;
  final String weekStart;
  final int bufferMin;
  final int maxChunksPerDay;
  final SchedulerMode mode;
  final bool learn;
  final bool switchBackOnRejection;
  final double rejectionLimit;
  final int rejectionWindow;

  /// After the model has been switched off by rejections, how many days
  /// after the last model decision it is given a fresh chance. Zero means
  /// never on its own.
  final int retryModelAfterDays;

  /// Whether the app may sometimes ask which time you would have preferred
  /// after you reject a choice.
  final bool askFeedback;
  final int maxQuestionsPerWeek;
  final List<TimeSlot> slots;
  final TravelProvider travelProvider;
  final int defaultTravelMode;
  final int askOverMin;
  final String osmRoutingUrl;
  final String osmGeocodingUrl;
  final List<PlaceSetting> places;
  final List<String> calendarsRead;
  final String calendarWrite;

  /// Minutes between automatic syncs while the app is open. Zero means only
  /// when the user asks.
  final int syncIntervalMin;

  /// Context name to a kind in [kinds], for example `deep` to `deep`.
  final Map<String, String> contextKinds;

  /// Settings this version does not know, kept so they are written back.
  final Map<String, Object?> extra;

  Settings copyWith({
    String? timeZone,
    String? weekStart,
    int? bufferMin,
    int? maxChunksPerDay,
    SchedulerMode? mode,
    bool? learn,
    bool? switchBackOnRejection,
    double? rejectionLimit,
    int? rejectionWindow,
    int? retryModelAfterDays,
    bool? askFeedback,
    int? maxQuestionsPerWeek,
    List<TimeSlot>? slots,
    TravelProvider? travelProvider,
    int? defaultTravelMode,
    int? askOverMin,
    String? osmRoutingUrl,
    String? osmGeocodingUrl,
    List<PlaceSetting>? places,
    List<String>? calendarsRead,
    String? calendarWrite,
    int? syncIntervalMin,
    Map<String, String>? contextKinds,
  }) => Settings(
    timeZone: timeZone ?? this.timeZone,
    weekStart: weekStart ?? this.weekStart,
    bufferMin: bufferMin ?? this.bufferMin,
    maxChunksPerDay: maxChunksPerDay ?? this.maxChunksPerDay,
    mode: mode ?? this.mode,
    learn: learn ?? this.learn,
    switchBackOnRejection: switchBackOnRejection ?? this.switchBackOnRejection,
    rejectionLimit: rejectionLimit ?? this.rejectionLimit,
    rejectionWindow: rejectionWindow ?? this.rejectionWindow,
    retryModelAfterDays: retryModelAfterDays ?? this.retryModelAfterDays,
    askFeedback: askFeedback ?? this.askFeedback,
    maxQuestionsPerWeek: maxQuestionsPerWeek ?? this.maxQuestionsPerWeek,
    slots: slots ?? this.slots,
    travelProvider: travelProvider ?? this.travelProvider,
    defaultTravelMode: defaultTravelMode ?? this.defaultTravelMode,
    askOverMin: askOverMin ?? this.askOverMin,
    osmRoutingUrl: osmRoutingUrl ?? this.osmRoutingUrl,
    osmGeocodingUrl: osmGeocodingUrl ?? this.osmGeocodingUrl,
    places: places ?? this.places,
    calendarsRead: calendarsRead ?? this.calendarsRead,
    calendarWrite: calendarWrite ?? this.calendarWrite,
    syncIntervalMin: syncIntervalMin ?? this.syncIntervalMin,
    contextKinds: contextKinds ?? this.contextKinds,
    extra: extra,
  );

  /// The travel table's long-trip limit.
  TravelTimes get travelTimes => TravelTimes(askOverMinutes: askOverMin);

  /// The mapping used to turn todo.txt lines into tasks for the week that
  /// starts on [weekStart]. Places are numbered in the order listed.
  MappingConfig mappingConfig(LocalDate weekStart) {
    final placeByName = <String, int>{};
    final placeOfContext = <String, int>{};
    for (var i = 0; i < places.length; i++) {
      placeByName.putIfAbsent(places[i].name.toLowerCase(), () => i);
      for (final c in places[i].contexts) {
        placeOfContext.putIfAbsent(c.toLowerCase(), () => i);
      }
    }
    return MappingConfig(
      weekStart: weekStart,
      kindOfContext: {
        for (final e in contextKinds.entries)
          if (kinds.contains(e.value))
            e.key.toLowerCase(): kinds.indexOf(e.value),
      },
      placeByName: placeByName,
      placeOfContext: placeOfContext,
      defaultMode: defaultTravelMode,
    );
  }
}

/// The result of reading settings text.
///
/// [settings] is always usable. [error] is set when the text was not valid
/// TOML at all, in which case the defaults are returned.
class SettingsResult {
  const SettingsResult(this.settings, this.warnings, {this.error});

  final Settings settings;
  final List<SettingsWarning> warnings;
  final String? error;
}

/// A table being read. It tracks the keys used so the rest can be kept.
class _Table {
  _Table(this.data, this.path, this.warnings);

  final Map<String, Object?> data;
  final String path;
  final List<SettingsWarning> warnings;
  final Set<String> _used = {};

  void _warn(String key, String message) =>
      warnings.add(SettingsWarning(path.isEmpty ? key : '$path.$key', message));

  Object? _raw(String key) {
    _used.add(key);
    return data[key];
  }

  String string(String key, String fallback, {bool allowEmpty = false}) {
    final v = _raw(key);
    if (v == null) return fallback;
    if (v is String && (allowEmpty || v.trim().isNotEmpty)) return v.trim();
    _warn(
      key,
      'expected a ${allowEmpty ? '' : 'non-empty '}text value; using "$fallback"',
    );
    return fallback;
  }

  bool boolean(String key, bool fallback) {
    final v = _raw(key);
    if (v == null) return fallback;
    if (v is bool) return v;
    _warn(key, 'expected true or false; using $fallback');
    return fallback;
  }

  int integer(String key, int fallback, {required int min, required int max}) {
    final v = _raw(key);
    if (v == null) return fallback;
    if (v is int && v >= min && v <= max) return v;
    _warn(key, 'expected a whole number from $min to $max; using $fallback');
    return fallback;
  }

  double number(
    String key,
    double fallback, {
    required double min,
    required double max,
  }) {
    final v = _raw(key);
    if (v == null) return fallback;
    if (v is num && v >= min && v <= max) return v.toDouble();
    _warn(key, 'expected a number from $min to $max; using $fallback');
    return fallback;
  }

  T option<T extends Enum>(
    String key,
    List<T> values,
    T fallback, {
    Map<String, T> names = const {},
  }) {
    final v = _raw(key);
    if (v == null) return fallback;
    if (v is String) {
      final s = v.trim().toLowerCase();
      if (names.containsKey(s)) return names[s]!;
      for (final e in values) {
        if (e.name.toLowerCase() == s) return e;
      }
    }
    _warn(
      key,
      'expected one of ${(names.isNotEmpty ? names.keys : values.map((e) => e.name)).join(', ')}; using ${fallback.name}',
    );
    return fallback;
  }

  List<String> strings(
    String key,
    List<String> fallback, {
    bool lower = false,
  }) {
    final v = _raw(key);
    if (v == null) return fallback;
    if (v is List && v.every((e) => e is String)) {
      final out = [
        for (final e in v.cast<String>())
          if (e.trim().isNotEmpty)
            lower
                ? e.trim().replaceFirst(RegExp(r'^@'), '').toLowerCase()
                : e.trim(),
      ];
      return out;
    }
    _warn(key, 'expected a list of text values');
    return fallback;
  }

  _Table? table(String key) {
    final v = _raw(key);
    if (v == null) return null;
    if (v is Map) {
      return _Table(
        Map<String, Object?>.from(v),
        path.isEmpty ? key : '$path.$key',
        warnings,
      );
    }
    _warn(key, 'expected a table');
    return null;
  }

  List<_Table> tables(String key) {
    final v = _raw(key);
    if (v == null) return [];
    if (v is List && v.every((e) => e is Map)) {
      return [
        for (var i = 0; i < v.length; i++)
          _Table(
            Map<String, Object?>.from(v[i] as Map),
            '${path.isEmpty ? key : '$path.$key'}[$i]',
            warnings,
          ),
      ];
    }
    _warn(key, 'expected a list of tables');
    return [];
  }

  /// Everything that was never read.
  Map<String, Object?> get leftover => {
    for (final e in data.entries)
      if (!_used.contains(e.key)) e.key: e.value,
  };

  /// Reports every key that was never read.
  void noteUnknown() {
    for (final k in leftover.keys) {
      _warn(k, 'unknown setting, kept as written');
    }
  }
}

final RegExp _zone = RegExp(
  r'^(device|[A-Za-z]+(?:[_+-][A-Za-z0-9]+)*(?:/[A-Za-z0-9]+(?:[_+-][A-Za-z0-9]+)*)*)$',
);

/// Reads settings text. Never throws: bad values become warnings and
/// defaults, and invalid TOML returns the defaults with [SettingsResult.error].
SettingsResult parseSettings(String source) {
  final warnings = <SettingsWarning>[];
  final Map<String, Object?> map;
  try {
    map = Map<String, Object?>.from(TomlDocument.parse(source).toMap());
  } catch (e) {
    return SettingsResult(Settings.defaults(), warnings, error: e.toString());
  }
  final d = Settings.defaults();
  final root = _Table(map, '', warnings);

  final version = root.integer(
    'version',
    settingsVersion,
    min: 1,
    max: 1000000,
  );
  if (version > settingsVersion) {
    warnings.add(
      SettingsWarning(
        'version',
        'written by a newer version ($version); unknown settings are kept',
      ),
    );
  }

  final time = root.table('time');
  final timeZone = time?.string('time_zone', d.timeZone) ?? d.timeZone;
  final weekStart =
      time?.string('week_start', d.weekStart).toLowerCase() ?? d.weekStart;
  var tz = timeZone;
  if (!_zone.hasMatch(timeZone)) {
    warnings.add(
      SettingsWarning(
        'time.time_zone',
        'expected "device" or a name like Europe/London; using device',
      ),
    );
    tz = 'device';
  }
  var ws = weekStart;
  if (!const {'monday', 'sunday', 'saturday'}.contains(weekStart)) {
    warnings.add(
      SettingsWarning(
        'time.week_start',
        'expected monday, sunday or saturday; using monday',
      ),
    );
    ws = 'monday';
  }
  final timeExtra = time?.leftover ?? const {};
  time?.noteUnknown();

  final sched = root.table('scheduling');
  final buffer =
      sched?.integer('buffer_min', d.bufferMin, min: 0, max: 120) ??
      d.bufferMin;
  final chunks =
      sched?.integer('max_chunks_per_day', d.maxChunksPerDay, min: 1, max: 8) ??
      d.maxChunksPerDay;
  final schedExtra = sched?.leftover ?? const {};
  sched?.noteUnknown();

  final scorer = root.table('scheduler');
  final mode =
      scorer?.option(
        'mode',
        SchedulerMode.values,
        d.mode,
        names: const {
          'algorithm': SchedulerMode.algorithm,
          'decision_model': SchedulerMode.decisionModel,
        },
      ) ??
      d.mode;
  final learn = scorer?.boolean('learn', d.learn) ?? d.learn;
  final switchBack =
      scorer?.boolean('switch_back_on_rejection', d.switchBackOnRejection) ??
      d.switchBackOnRejection;
  final limit =
      scorer?.number('rejection_limit', d.rejectionLimit, min: 0.1, max: 1.0) ??
      d.rejectionLimit;
  final window =
      scorer?.integer('rejection_window', d.rejectionWindow, min: 5, max: 50) ??
      d.rejectionWindow;
  final retryDays =
      scorer?.integer(
        'retry_model_after_days',
        d.retryModelAfterDays,
        min: 0,
        max: 365,
      ) ??
      d.retryModelAfterDays;
  final askQuestions =
      scorer?.boolean('ask_feedback', d.askFeedback) ?? d.askFeedback;
  final perWeek =
      scorer?.integer(
        'max_questions_per_week',
        d.maxQuestionsPerWeek,
        min: 0,
        max: 20,
      ) ??
      d.maxQuestionsPerWeek;
  final scorerExtra = scorer?.leftover ?? const {};
  scorer?.noteUnknown();

  final slots = <TimeSlot>[];
  final slotTables = root.tables('slot');
  final hasSlotKey = map.containsKey('slot');
  for (final t in slotTables) {
    final name = t.string('name', '');
    final start = _parseClock(t.string('start', ''));
    final end = _parseClock(t.string('end', ''));
    final days = parseDays(t.string('days', 'daily'));
    final rule = t.option('rule', SlotRule.values, SlotRule.free);
    var contexts = t.strings('contexts', const [], lower: true);
    final severity = t.option('severity', Severity.values, Severity.soft);
    final extra = t.leftover;
    t.noteUnknown();
    if (name.isEmpty ||
        start == null ||
        end == null ||
        start == end ||
        days == null) {
      warnings.add(
        SettingsWarning(
          t.path,
          'a slot needs a name, a start and end as HH:MM that differ, and valid days; skipped',
        ),
      );
      continue;
    }
    var effective = rule;
    if (rule == SlotRule.context && contexts.isEmpty) {
      warnings.add(
        SettingsWarning(
          t.path,
          'a context slot needs contexts; treated as free',
        ),
      );
      effective = SlotRule.free;
    }
    if (effective != SlotRule.context) contexts = const [];
    slots.add(
      TimeSlot(
        name: name,
        startMin: start,
        endMin: end,
        days: days,
        rule: effective,
        contexts: contexts,
        severity: severity,
        extra: extra,
      ),
    );
  }

  final travel = root.table('travel');
  final provider =
      travel?.option('provider', TravelProvider.values, d.travelProvider) ??
      d.travelProvider;
  final modeName =
      travel
          ?.string('default_mode', travelModes[d.defaultTravelMode])
          .toLowerCase() ??
      travelModes[d.defaultTravelMode];
  var modeIndex = travelModes.indexOf(modeName);
  if (modeIndex < 0) {
    warnings.add(
      SettingsWarning(
        'travel.default_mode',
        'expected one of ${travelModes.join(', ')}; using ${travelModes[d.defaultTravelMode]}',
      ),
    );
    modeIndex = d.defaultTravelMode;
  }
  final ask =
      travel?.integer('ask_over_min', d.askOverMin, min: 15, max: 600) ??
      d.askOverMin;
  String url(String key) {
    final v = travel?.string(key, '', allowEmpty: true) ?? '';
    if (v.isEmpty) return '';
    final u = Uri.tryParse(v);
    if (u != null &&
        (u.scheme == 'http' || u.scheme == 'https') &&
        u.host.isNotEmpty) {
      return v;
    }
    warnings.add(
      SettingsWarning(
        'travel.$key',
        'expected an http or https address; ignored',
      ),
    );
    return '';
  }

  final routing = url('osm_routing_url');
  final geocoding = url('osm_geocoding_url');
  final travelExtra = travel?.leftover ?? const {};
  travel?.noteUnknown();

  final places = <PlaceSetting>[];
  final seen = <String>{};
  for (final t in root.tables('place')) {
    final name = t.string('name', '');
    final address = t.string('address', '', allowEmpty: true);
    final contexts = t.strings('contexts', const [], lower: true);
    final extra = t.leftover;
    t.noteUnknown();
    if (name.isEmpty) {
      warnings.add(SettingsWarning(t.path, 'a place needs a name; skipped'));
      continue;
    }
    if (!seen.add(name.toLowerCase())) {
      warnings.add(
        SettingsWarning(
          t.path,
          'a place named "$name" already exists; skipped',
        ),
      );
      continue;
    }
    places.add(
      PlaceSetting(
        name: name,
        address: address,
        contexts: contexts,
        extra: extra,
      ),
    );
  }

  final cals = root.table('calendars');
  final read = cals?.strings('read', d.calendarsRead) ?? d.calendarsRead;
  final write = cals?.string('write', d.calendarWrite) ?? d.calendarWrite;
  final syncEvery =
      cals?.integer(
        'sync_interval_min',
        d.syncIntervalMin,
        min: 0,
        max: 1440,
      ) ??
      d.syncIntervalMin;
  final calsExtra = cals?.leftover ?? const {};
  cals?.noteUnknown();

  final ck = root.table('context_kinds');
  final contextKinds = <String, String>{};
  if (ck != null) {
    for (final e in ck.data.entries) {
      final v = e.value;
      if (v is String && kinds.contains(v.toLowerCase())) {
        contextKinds[e.key.replaceFirst(RegExp(r'^@'), '').toLowerCase()] = v
            .toLowerCase();
      } else {
        warnings.add(
          SettingsWarning(
            'context_kinds.${e.key}',
            'expected one of ${kinds.join(', ')}; ignored',
          ),
        );
      }
      ck._used.add(e.key);
    }
  }

  final rootExtra = {for (final e in root.leftover.entries) e.key: e.value};
  for (final k in root.leftover.keys) {
    warnings.add(SettingsWarning(k, 'unknown setting, kept as written'));
  }

  return SettingsResult(
    Settings(
      timeZone: tz,
      weekStart: ws,
      bufferMin: buffer,
      maxChunksPerDay: chunks,
      mode: mode,
      learn: learn,
      switchBackOnRejection: switchBack,
      rejectionLimit: limit,
      rejectionWindow: window,
      retryModelAfterDays: retryDays,
      askFeedback: askQuestions,
      maxQuestionsPerWeek: perWeek,
      slots: hasSlotKey ? slots : d.slots,
      travelProvider: provider,
      defaultTravelMode: modeIndex,
      askOverMin: ask,
      osmRoutingUrl: routing,
      osmGeocodingUrl: geocoding,
      places: map.containsKey('place') ? places : d.places,
      calendarsRead: read.isEmpty ? d.calendarsRead : read,
      calendarWrite: write,
      syncIntervalMin: syncEvery,
      contextKinds: map.containsKey('context_kinds')
          ? contextKinds
          : d.contextKinds,
      extra: {
        ...rootExtra,
        if (timeExtra.isNotEmpty) '_time': timeExtra,
        if (schedExtra.isNotEmpty) '_scheduling': schedExtra,
        if (scorerExtra.isNotEmpty) '_scheduler': scorerExtra,
        if (travelExtra.isNotEmpty) '_travel': travelExtra,
        if (calsExtra.isNotEmpty) '_calendars': calsExtra,
      },
    ),
    warnings,
  );
}

/// Writes [s] as TOML. Reading the result gives back equal settings.
String settingsToToml(Settings s) {
  Map<String, Object?> withExtra(Map<String, Object?> known, String key) {
    final extra = s.extra[key];
    return extra is Map
        ? {...Map<String, Object?>.from(extra), ...known}
        : known;
  }

  final map = <String, Object?>{
    'version': settingsVersion,
    'time': withExtra({
      'time_zone': s.timeZone,
      'week_start': s.weekStart,
    }, '_time'),
    'scheduling': withExtra({
      'buffer_min': s.bufferMin,
      'max_chunks_per_day': s.maxChunksPerDay,
    }, '_scheduling'),
    'scheduler': withExtra({
      'mode': s.mode == SchedulerMode.algorithm
          ? 'algorithm'
          : 'decision_model',
      'learn': s.learn,
      'switch_back_on_rejection': s.switchBackOnRejection,
      'rejection_limit': s.rejectionLimit,
      'rejection_window': s.rejectionWindow,
      'retry_model_after_days': s.retryModelAfterDays,
      'ask_feedback': s.askFeedback,
      'max_questions_per_week': s.maxQuestionsPerWeek,
    }, '_scheduler'),
    'travel': withExtra({
      'provider': s.travelProvider.name,
      'default_mode': travelModes[s.defaultTravelMode],
      'ask_over_min': s.askOverMin,
      'osm_routing_url': s.osmRoutingUrl,
      'osm_geocoding_url': s.osmGeocodingUrl,
    }, '_travel'),
    'calendars': withExtra({
      'read': s.calendarsRead,
      'write': s.calendarWrite,
      'sync_interval_min': s.syncIntervalMin,
    }, '_calendars'),
    'context_kinds': s.contextKinds,
    'slot': [
      for (final t in s.slots)
        {
          ...t.extra,
          'name': t.name,
          'start': _clock(t.startMin),
          'end': _clock(t.endMin),
          'days': formatDays(t.days),
          'rule': t.rule.name,
          if (t.rule == SlotRule.context) 'contexts': t.contexts,
          'severity': t.severity.name,
        },
    ],
    'place': [
      for (final p in s.places)
        {
          ...p.extra,
          'name': p.name,
          'address': p.address,
          'contexts': p.contexts,
        },
    ],
  };
  for (final e in s.extra.entries) {
    if (!e.key.startsWith('_') && !map.containsKey(e.key)) map[e.key] = e.value;
  }
  return TomlDocument.fromMap(map).toString();
}
