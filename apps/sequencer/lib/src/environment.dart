import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';

import 'calendar_connection.dart';
import 'connection.dart';
import 'secrets.dart';
import 'secrets_default.dart';

/// Everything the screens use, built once at start-up.
class AppEnvironment {
  AppEnvironment({
    required this.db,
    this.zone = const DeviceZone(),
    String? shippedWeights,
    DateTime Function()? clock,
    CalendarConnection? connection,
    this.mapFor,
    SecretStore? secrets,
  }) : now = clock ?? (() => DateTime.now().toUtc()),
       secrets = secrets ?? defaultSecretStore(),
       connection =
           connection ?? GoogleConnection(secrets ?? defaultSecretStore()),
       appState = AppStateRepository(db),
       places = PlacesRepository(db),
       travelRefresher = TravelRefresher(db),
       tasks = TasksRepository(db),
       placements = PlacementsRepository(db),
       events = EventsRepository(db),
       travel = TravelRepository(db),
       settings = SettingsRepository(db),
       planning = PlanningService(
         db,
         zone: zone,
         shippedWeightsJson: shippedWeights,
       ),
       learning = LearningService(db, shippedWeightsJson: shippedWeights) {
    feedback = FeedbackService(db, planning, learning);
  }

  /// Where the user's own Google Maps key is kept.
  static const googleKeyName = 'google_maps_key';

  /// The map service the settings choose, or null when there is none to use:
  /// travel times are off, or Google Maps is chosen and no key has been saved.
  Future<MapService?> mapService(Settings s) async {
    final override = mapFor;
    if (override != null) return override(s);
    switch (s.travelProvider) {
      case TravelProvider.osm:
        return OsmTravelProvider(
          http.Client(),
          geocodingBase: s.osmGeocodingUrl,
          routingBase: s.osmRoutingUrl,
        );
      case TravelProvider.google:
        final String? key;
        try {
          key = await secrets.read(googleKeyName);
        } on Object {
          return null;
        }
        return key == null || key.isEmpty
            ? null
            : GoogleMapsProvider(http.Client(), key);
      case TravelProvider.off:
        return null;
    }
  }

  /// Opens the stored database and loads the scorer weights that ship with
  /// the app.
  static Future<AppEnvironment> open() async {
    final db = await openAppDatabase();
    final weights = await rootBundle.loadString('assets/weights.json');
    return AppEnvironment(db: db, shippedWeights: weights);
  }

  final SequencerDatabase db;
  final ZoneClock zone;

  /// The current instant, replaceable in tests.
  final DateTime Function() now;
  final CalendarConnection connection;
  final PlacesRepository places;
  final TravelRefresher travelRefresher;

  /// Replaces the map service the settings choose, for tests.
  final MapService? Function(Settings)? mapFor;
  final SecretStore secrets;
  final AppStateRepository appState;
  final TasksRepository tasks;
  final PlacementsRepository placements;
  final EventsRepository events;
  final TravelRepository travel;
  final SettingsRepository settings;
  final PlanningService planning;
  final LearningService learning;
  late final FeedbackService feedback;

  Future<void> dispose() => db.close();
}
