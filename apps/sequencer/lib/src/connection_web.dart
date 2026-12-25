import 'package:drift/wasm.dart';
import 'package:sequencer_data/sequencer_data.dart';

/// Opens the database in the browser. Drift picks the best storage the
/// browser offers, and keeps using the one it started with.
Future<SequencerDatabase> openAppDatabase() async {
  final result = await WasmDatabase.open(
    databaseName: 'sequencer',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
    localSetup: SequencerDatabase.configure,
  );
  return SequencerDatabase(result.resolvedExecutor);
}
