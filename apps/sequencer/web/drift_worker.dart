import 'package:drift/wasm.dart';
import 'package:sequencer_data/sequencer_data.dart';

/// The web worker that holds the database. Every connection it opens needs
/// the same setup as on the other platforms, which is why this is compiled
/// here and not taken from a drift release. Build it with
/// `dart compile js -O4 web/drift_worker.dart -o web/drift_worker.js`.
void main() => WasmDatabase.workerMainForOpen(
  setupAllDatabases: SequencerDatabase.configure,
);
