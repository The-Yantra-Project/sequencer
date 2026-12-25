import 'package:material_ui/material_ui.dart';

import 'src/app.dart';
import 'src/controller.dart';
import 'src/environment.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final env = await AppEnvironment.open();
    final controller = AppController(env);
    runApp(SequencerApp(controller: controller));
    await controller.load();
    if (controller.connection.signedIn) await controller.syncNow();
  } on Object catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Sequencer could not start.\n\n$e'),
            ),
          ),
        ),
      ),
    );
  }
}
