import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';

import 'calendar_connection.dart';

import 'environment.dart';

enum BlockKind { task, event, travel, missed, done }

/// One block to draw in a week.
class WeekBlock {
  const WeekBlock({
    required this.title,
    required this.kind,
    required this.date,
    required this.day,
    required this.startMin,
    required this.endMin,
    this.subtitle,
    this.pinned = false,
    this.taskId,
  });

  final String title;
  final String? subtitle;
  final BlockKind kind;

  /// The wall-clock date the block starts on.
  final LocalDate date;

  /// Days from the first day of the range it was loaded for, 0 for the first.
  final int day;

  /// Minutes from midnight on the wall clock.
  final int startMin;
  final int endMin;
  final bool pinned;
  final String? taskId;
}

enum PhoneView { agenda, week }

/// The days an agenda reaches, and what is in them.
class AgendaData {
  const AgendaData(this.from, this.to, this.blocks);

  /// The first day loaded, and the day after the last.
  final LocalDate from;
  final LocalDate to;
  final List<WeekBlock> blocks;

  /// The days that have something in them, earliest first.
  List<LocalDate> get days {
    final set = {for (final b in blocks) b.date};
    return set.toList()..sort();
  }

  List<WeekBlock> on(LocalDate d) =>
      blocks.where((b) => b.date == d).toList()
        ..sort((a, b) => a.startMin.compareTo(b.startMin));
}

/// A week ready to draw.
class WeekData {
  const WeekData(this.grid, this.blocks);

  final WeekGrid grid;
  final List<WeekBlock> blocks;
}

/// What the screens show and the actions they take.
class AppController extends ChangeNotifier {
  AppController(this.env);

  final AppEnvironment env;

  LocalDate? _weekStart;
  WeekData? week;
  List<StoredTask> queue = const [];
  Settings settings = Settings.defaults();
  List<SettingsWarning> settingsWarnings = const [];
  GateStatus? gate;
  AccountState connection = const AccountState(
    hasClient: false,
    signedIn: false,
  );
  bool syncing = false;
  bool signingIn = false;
  String? syncError;
  DateTime? lastSync;
  String? lastSyncSummary;

  /// Planned tasks that would have to move, after the calendar changed.
  int reviewCount = 0;
  List<RemoteCalendar> calendars = const [];
  Completer<void>? _cancelSignIn;
  bool travelRefreshing = false;

  /// Whether a Google Maps key is saved on this device. The key itself is
  /// never held here.
  bool googleKeySaved = false;
  String? travelMessage;

  /// Which places the map has found, by name.
  Map<String, bool> placeLocated = const {};
  PhoneView phoneView = PhoneView.agenda;
  AgendaData? agenda;

  /// The day the agenda should scroll to, and a counter that changes each
  /// time it should.
  LocalDate? agendaFocus;
  int agendaFocusTick = 0;

  /// The day picked in the compact week.
  LocalDate? selectedDay;
  bool loading = false;
  String? error;
  final Map<String, String> _titles = {};

  static const _lastSyncKey = 'last_sync';

  LocalDate? get weekStart => _weekStart;

  /// The current time on the wall clock, as a plain date and time.
  DateTime wall(DateTime utc) {
    final (d, m) = env.zone.fromUtc(utc);
    return DateTime(d.year, d.month, d.day, m ~/ 60, m % 60);
  }

  String titleOf(String taskId) => _titles[taskId] ?? taskId;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final now = env.now();
      final loaded = await env.settings.load();
      settings = loaded.settings;
      settingsWarnings = loaded.warnings;
      googleKeySaved = await _hasGoogleKey();
      _weekStart ??= env.planning.weekStartFor(now, settings);
      final grid = WeekGrid(_weekStart!, env.zone);
      await env.placements.markMissed(now);

      final blocks = await _blocks(grid.start, grid.start.addDays(nDays));
      week = WeekData(grid, blocks);
      if (agenda != null) agenda = await _agenda(agenda!.from, agenda!.to);
      queue = await env.tasks.queue();
      for (final t in queue) {
        _titles[t.id] = t.todo.text.isEmpty ? t.id : t.todo.text;
      }
      gate = await env.planning.gateStatus(now, settings: settings);
      connection = await env.connection.state();
      placeLocated = {
        for (final p in await env.places.all()) p.name: p.row.lat != null,
      };
      lastSync ??= await env.appState.getTime(_lastSyncKey);
      _restartSyncTimer();
    } on Object catch (e) {
      error = '$e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Everything on the calendar from [from] up to but not including [to].
  Future<List<WeekBlock>> _blocks(LocalDate from, LocalDate to) async {
    final fromUtc = env.zone.toUtc(from, 0);
    final toUtc = env.zone.toUtc(to, 0);
    final blocks = <WeekBlock>[];
    WeekBlock make(
      String title,
      BlockKind kind,
      DateTime startUtc,
      DateTime endUtc, {
      String? sub,
      bool pinned = false,
      String? taskId,
    }) {
      final (date, startMin) = env.zone.fromUtc(startUtc);
      final (_, endMin) = env.zone.fromUtc(endUtc);
      return WeekBlock(
        title: title,
        subtitle: sub,
        kind: kind,
        date: date,
        day: date.daysSince(from),
        startMin: startMin,
        endMin: endMin <= startMin ? 24 * 60 : endMin,
        pinned: pinned,
        taskId: taskId,
      );
    }

    for (final p in await env.placements.between(fromUtc, toUtc)) {
      if (!_titles.containsKey(p.taskId)) {
        final t = await env.tasks.get(p.taskId);
        if (t != null) {
          _titles[p.taskId] = t.todo.text.isEmpty ? p.taskId : t.todo.text;
        }
      }
      final kind = switch (p.state) {
        PlacementState.done => BlockKind.done,
        PlacementState.missed => BlockKind.missed,
        _ => BlockKind.task,
      };
      final suffix = p.chunkCount > 1
          ? ' (${p.chunkIdx + 1}/${p.chunkCount})'
          : '';
      blocks.add(
        make(
          '${titleOf(p.taskId)}$suffix',
          kind,
          p.startAt,
          p.endAt,
          pinned: p.pinned,
          taskId: p.taskId,
        ),
      );
    }
    for (final e in await env.events.between(fromUtc, toUtc)) {
      if (e.ownership == Ownership.owned) continue;
      blocks.add(
        make(e.title, BlockKind.event, e.startAt, e.endAt, sub: e.location),
      );
    }
    for (final t in await env.travel.blocks(within: (fromUtc, toUtc))) {
      blocks.add(
        make(
          'Travel · ${t.minutes} min',
          BlockKind.travel,
          t.startAt,
          t.endAt,
          sub: travelModes[t.mode.clamp(0, travelModes.length - 1)],
        ),
      );
    }
    return blocks..removeWhere((b) => b.day < 0 || b.day >= to.daysSince(from));
  }

  Future<AgendaData> _agenda(LocalDate from, LocalDate to) async =>
      AgendaData(from, to, await _blocks(from, to));

  /// Days before and after the focus day that the agenda loads at first.
  static const agendaBefore = 7;
  static const agendaAfter = 60;
  static const agendaStep = 30;

  LocalDate _today() => env.zone.fromUtc(env.now()).$1;

  /// Today's date on the wall clock.
  LocalDate get today => _today();

  /// Loads the agenda around [day] (today by default) and scrolls to it.
  Future<void> focusAgenda([LocalDate? day]) async {
    final d = day ?? _today();
    final a = agenda;
    if (a == null || d.compareTo(a.from) < 0 || d.compareTo(a.to) >= 0) {
      agenda = await _agenda(d.addDays(-agendaBefore), d.addDays(agendaAfter));
    }
    agendaFocus = d;
    agendaFocusTick++;
    notifyListeners();
  }

  /// Reaches further back, or further ahead, in the agenda.
  Future<void> extendAgenda({required bool later}) async {
    final a =
        agenda ??
        await _agenda(
          _today().addDays(-agendaBefore),
          _today().addDays(agendaAfter),
        );
    agenda = later
        ? await _agenda(a.from, a.to.addDays(agendaStep))
        : await _agenda(a.from.addDays(-agendaStep), a.to);
    notifyListeners();
  }

  /// The days between [from] and [to] that have something on them, for the
  /// date picker's dots.
  Future<Set<LocalDate>> datesWithItems(LocalDate from, LocalDate to) async => {
    for (final b in await _blocks(from, to)) b.date,
  };

  /// Picks a day in the compact week.
  void selectDay(LocalDate d) {
    selectedDay = d;
    notifyListeners();
  }

  /// Switches to the agenda and scrolls it to [day].
  Future<void> openDayInAgenda(LocalDate day) async {
    phoneView = PhoneView.agenda;
    await focusAgenda(day);
  }

  Future<void> setPhoneView(PhoneView v) async {
    phoneView = v;
    if (v == PhoneView.agenda && agenda == null) {
      await focusAgenda();
    } else {
      notifyListeners();
    }
  }

  /// Shows the week that contains [day], with that day picked.
  Future<void> showWeekOf(LocalDate day) async {
    _weekStart = env.planning.weekStartFor(
      env.zone.toUtc(day, 12 * 60),
      settings,
    );
    selectedDay = day;
    await load();
  }

  /// Goes to a day in whichever phone view is showing.
  Future<void> jumpTo(LocalDate day) async {
    if (phoneView == PhoneView.agenda) {
      await focusAgenda(day);
    } else {
      await showWeekOf(day);
    }
  }

  Future<void> shiftWeek(int weeks) async {
    _weekStart = (_weekStart ?? env.planning.weekStartFor(env.now(), settings))
        .addDays(7 * weeks);
    await load();
  }

  Future<void> goToToday() async {
    _weekStart = null;
    selectedDay = null;
    await load();
  }

  /// Adds a task from a todo.txt line.
  Future<StoredTask> addTask(String line) async {
    final t = await env.tasks.add(line, now: env.now());
    await load();
    return t;
  }

  Future<void> deleteTask(String id) async {
    await env.tasks.delete(id);
    await load();
  }

  Future<void> completeTask(String id) async {
    await env.tasks.complete(id, env.now());
    await load();
  }

  /// Makes sure travel times are on hand. A problem is reported in
  /// [travelMessage] and planning goes on with estimates.
  Future<void> refreshTravel({bool force = false}) async {
    if (travelRefreshing) return;
    final map = await env.mapService(settings);
    if (map == null) {
      travelMessage = switch (settings.travelProvider) {
        TravelProvider.google => 'Add your Google Maps key on the Places page to get real times. Trips use estimates until then.',
        _ => 'Travel times are off, so trips use estimates.',
      };
      notifyListeners();
      return;
    }
    travelRefreshing = true;
    travelMessage = null;
    notifyListeners();
    try {
      final modes = <int>{
        settings.defaultTravelMode,
        for (final t in await env.tasks.open()) ?t.todo.mode,
      };
      final r = await env.travelRefresher.refresh(
        provider: map,
        settings: settings,
        modes: modes,
        now: env.now(),
        force: force,
      );
      travelMessage = _travelSummary(r);
      await load();
    } on Object catch (e) {
      travelMessage =
          'Could not update travel times: ${_describe(e)} Trips use estimates until it works.';
    } finally {
      travelRefreshing = false;
      notifyListeners();
    }
  }

  String _travelSummary(RefreshReport r) {
    if (r.error != null) {
      return 'Could not update travel times. ${r.error} Trips use estimates until it works.';
    }
    final parts = <String>[
      if (r.notFound.isNotEmpty)
        'The map does not know the address of ${r.notFound.join(', ')}.',
      if (r.noAddress.isNotEmpty)
        '${r.noAddress.join(', ')} ${r.noAddress.length == 1 ? 'has' : 'have'} no address yet.',
      if (r.unroutable > 0)
        '${r.unroutable} ${r.unroutable == 1 ? 'trip has' : 'trips have'} no route.',
      if (r.unsupported.isNotEmpty)
        '${settings.travelProvider == TravelProvider.google ? 'Google Maps' : 'OpenStreetMap'} cannot plan ${r.unsupported.map((m) => travelModes[m]).join(' or ')} trips, so those stay estimates.',
    ];
    final updated = r.fetched > 0
        ? 'Updated ${r.fetched} ${r.fetched == 1 ? 'trip' : 'trips'}.'
        : 'Travel times are up to date.';
    return [updated, ...parts].join(' ');
  }

  /// Plans the week and returns the preview to show. Travel times are
  /// brought up to date first.
  Future<PreviewSession> startPreview() async {
    await refreshTravel();
    return PreviewSession.start(
      env.planning,
      env.learning,
      feedback: env.feedback,
      now: env.now(),
      weekStart: _weekStart,
    );
  }

  /// Keeps the Google Maps key in the platform's secret storage, not in the
  /// settings document or the database.
  Future<bool> _hasGoogleKey() async {
    try {
      return ((await env.secrets.read(AppEnvironment.googleKeyName)) ?? '')
          .isNotEmpty;
    } on Object {
      return false;
    }
  }

  Future<void> saveGoogleKey(String key) async {
    final k = key.trim();
    if (k.isEmpty) return;
    try {
      await env.secrets.write(AppEnvironment.googleKeyName, k);
      googleKeySaved = true;
      travelMessage = null;
    } on Object {
      travelMessage = 'The key could not be saved, because the system keyring is not available. Unlock it and try again.';
    }
    notifyListeners();
  }

  Future<void> removeGoogleKey() async {
    try {
      await env.secrets.delete(AppEnvironment.googleKeyName);
      googleKeySaved = false;
      travelMessage = null;
    } on Object {
      travelMessage = 'The key could not be removed, because the system keyring is not available.';
    }
    notifyListeners();
  }

  Future<void> saveSettings(Settings s) async {
    await env.settings.save(s, now: env.now());
    await load();
  }

  /// Saves settings written as TOML. Invalid text leaves the old settings.
  Future<SettingsResult> importToml(String toml) async {
    final r = await env.settings.import(toml, now: env.now());
    await load();
    return r;
  }

  String _describe(Object e) {
    final name = e.runtimeType.toString();
    if (e is SignedOut) return e.reason;
    if (e is OAuthException || e is CalendarException) return '$e';
    if (e is http.ClientException ||
        name.contains('SocketException') ||
        name.contains('ClientException') ||
        name.contains('Handshake')) {
      return 'Could not reach Google. Check your connection and try again.';
    }
    return '$e';
  }

  Timer? _syncTimer;
  int _syncTimerEvery = 0;

  /// Syncs every `sync_interval_min` minutes while the app is open and signed
  /// in. It is rebuilt only when that interval, or being signed in, changes.
  void _restartSyncTimer() {
    final every = connection.signedIn ? settings.syncIntervalMin : 0;
    if (every == _syncTimerEvery) return;
    _syncTimer?.cancel();
    _syncTimerEvery = every;
    _syncTimer = every == 0
        ? null
        : Timer.periodic(Duration(minutes: every), (_) => syncNow());
  }

  /// Syncs when the app comes back to the front, unless one ran recently.
  /// Quietly does nothing when signed out or when automatic sync is off.
  Future<void> syncIfDue() async {
    final every = settings.syncIntervalMin;
    if (!connection.signedIn || every == 0) return;
    final last = lastSync;
    if (last != null && env.now().difference(last) < Duration(minutes: every)) {
      return;
    }
    await syncNow();
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  /// Reads the calendar, learns from times the user chose, and writes the
  /// plan. Quietly does nothing when nobody is signed in.
  Future<void> syncNow() async {
    if (syncing) return;
    syncing = true;
    syncError = null;
    notifyListeners();
    try {
      final state = await env.connection.state();
      if (!state.signedIn) return;
      final gateway = await env.connection.gateway();
      final now = env.now();
      final engine = SyncEngine(env.db, gateway);
      final pull = await engine.pull(now: now);
      final learned = await env.feedback.learnFromEdits(now: now);
      final push = await engine.push(now: now);
      final problems = [...pull.failures, ...push.failures];
      lastSync = now;
      await env.appState.setTime(_lastSyncKey, now);
      lastSyncSummary = [
        '${pull.events} events read',
        if (pull.adopted > 0) '${pull.adopted} adopted as tasks',
        if (pull.movedByUser > 0) '${pull.movedByUser} moved by you',
        if (pull.dropped > 0) '${pull.dropped} deleted on the calendar',
        if (push.created + push.updated + push.deleted > 0)
          '${push.created + push.updated + push.deleted} written',
        if (push.conflicts > 0)
          '${push.conflicts} skipped because they changed meanwhile',
        if (learned.logged > 0)
          'learned from ${learned.logged} of your choices',
      ].join(', ');
      if (problems.isNotEmpty) {
        syncError = '${problems.length} problem(s), first: ${problems.first}';
      }
      await load();
      final plan = await env.planning.plan(now: now, weekStart: _weekStart);
      reviewCount = plan.effective.where((c) => c.before.isNotEmpty).length;
    } on Object catch (e) {
      syncError = _describe(e);
    } finally {
      syncing = false;
      notifyListeners();
    }
  }

  /// Saves the OAuth client the user created in Google Cloud.
  Future<void> saveClient(String clientId, String clientSecret) async {
    await env.connection.saveClient(clientId, clientSecret);
    await load();
  }

  /// Signs in through the browser, then syncs.
  Future<void> signIn() async {
    if (signingIn) return;
    _cancelSignIn = Completer<void>();
    signingIn = true;
    syncError = null;
    notifyListeners();
    try {
      await env.connection.signIn(cancel: _cancelSignIn!.future);
    } on SignedOut {
      // The user stopped waiting.
    } on Object catch (e) {
      syncError = _describe(e);
    } finally {
      signingIn = false;
      _cancelSignIn = null;
    }
    await load();
    if (connection.signedIn) {
      await loadCalendars();
      await syncNow();
    }
    notifyListeners();
  }

  void cancelSignIn() {
    final c = _cancelSignIn;
    if (c != null && !c.isCompleted) c.complete();
  }

  Future<void> signOut() async {
    await env.connection.signOut();
    calendars = const [];
    reviewCount = 0;
    lastSyncSummary = null;
    syncError = null;
    await load();
  }

  /// The calendars the account can see, for choosing where to write.
  Future<void> loadCalendars() async {
    try {
      calendars = await (await env.connection.gateway()).calendars();
    } on Object catch (e) {
      syncError = _describe(e);
    }
    notifyListeners();
  }

  Future<void> setWriteCalendar(String id) =>
      saveSettings(settings.copyWith(calendarWrite: id));

  Future<void> tryModelAgain() async {
    await env.planning.tryModelAgain(env.now());
    await load();
  }
}

/// Gives the screens the controller and rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope above this widget');
    return scope!.notifier!;
  }
}
