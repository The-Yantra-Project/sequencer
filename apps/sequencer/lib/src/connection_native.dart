import 'dart:io';

import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sequencer_data/sequencer_data.dart';

/// Opens the database file in the app's own folder.
Future<SequencerDatabase> openAppDatabase() async {
  final dir = await getApplicationSupportDirectory();
  await dir.create(recursive: true);
  final file = File(p.join(dir.path, 'sequencer.sqlite'));
  return SequencerDatabase(
    NativeDatabase.createInBackground(file, setup: SequencerDatabase.configure),
  );
}
