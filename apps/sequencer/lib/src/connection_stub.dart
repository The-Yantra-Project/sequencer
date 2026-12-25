import 'package:sequencer_data/sequencer_data.dart';

/// Where the database is not available yet: in a browser.
Future<SequencerDatabase> openAppDatabase() async => throw UnsupportedError(
  'Storing data in a browser is not set up yet. Use the Linux or Android app.',
);
