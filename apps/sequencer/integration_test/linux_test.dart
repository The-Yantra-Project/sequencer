// Drives the real app on a real desktop: the real database file, the real
// system keyring and the real window. It needs XDG_DATA_HOME to point at a
// scratch folder so that nobody's own data is touched:
//   XDG_DATA_HOME=$(mktemp -d) flutter test integration_test/linux_test.dart -d linux
// It writes one dummy value to the keyring and removes it again.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sequencer/src/app.dart';
import 'package:sequencer/src/controller.dart';
import 'package:sequencer/src/environment.dart';
import 'package:sequencer_core/sequencer_core.dart';

const _dummyKey = 'SEQUENCER-INTEGRATION-TEST-KEY';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 8; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('the real app: storage, planning, keyring and a restart', (
    t,
  ) async {
    final scratch = Platform.environment['XDG_DATA_HOME'];
    final dir = await getApplicationSupportDirectory();
    if (scratch == null || !dir.path.startsWith(scratch)) {
      fail(
        'Set XDG_DATA_HOME to a scratch folder first. The data folder would be ${dir.path}.',
      );
    }

    final started = Stopwatch()..start();
    var env = await AppEnvironment.open();
    var controller = AppController(env);
    await controller.load();
    // ignore: avoid_print
    print(
      'opened and loaded in ${started.elapsedMilliseconds} ms, data in ${dir.path}',
    );
    expect(File('${dir.path}/sequencer.sqlite').existsSync(), isTrue);
    final fk = await env.db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(
      fk.data.values.first,
      1,
      reason: 'foreign keys are on in the real database',
    );
    expect(
      controller.googleKeySaved,
      isFalse,
      reason: 'no Maps key at the start, so nothing of the user\'s is in the keyring',
    );

    await t.pumpWidget(SequencerApp(controller: controller));
    await settle(t);

    Future<void> openAdd() async {
      if (find.byType(TextField).evaluate().isEmpty) {
        await t.tap(find.widgetWithText(OutlinedButton, 'Add task'));
        await settle(t);
      }
    }

    await openAdd();
    await t.enterText(
      find.byType(TextField).first,
      '(A) Write report @deep dur:2h id:rep',
    );
    await t.pump();
    await t.tap(find.widgetWithText(FilledButton, 'Add'));
    await settle(t);
    expect(controller.queue.length, 1);

    await t.tap(find.textContaining('Schedule 1 task'));
    await settle(t);
    await settle(t);
    expect(find.text('Review the plan'), findsOneWidget);
    // ignore: avoid_print
    print('travel message after previewing: ${controller.travelMessage}');
    await t.tap(find.textContaining('Apply 1 change'));
    await settle(t);
    await settle(t);
    await controller.load();
    expect(controller.queue, isEmpty);
    final placed = await env.placements.between(
      DateTime.utc(2026, 1, 1),
      DateTime.utc(2028, 1, 1),
    );
    expect(placed, hasLength(1));
    // ignore: avoid_print
    print(
      'placed at ${placed.single.startAt.toLocal()} to ${placed.single.endAt.toLocal()}',
    );

    // The keyring: write a dummy value, read it back through the app, remove it.
    await t.tap(find.text('Settings').last);
    await settle(t);
    await t.dragUntilVisible(
      find.text('Places and travel'),
      find.byType(ListView).first,
      const Offset(0, -150),
    );
    await t.tap(find.text('Places and travel'));
    await settle(t);
    await t.tap(find.text('Google Maps'));
    await settle(t);
    await t.enterText(
      find.widgetWithText(TextField, 'Google Maps key'),
      _dummyKey,
    );
    await t.tap(find.text('Save key'));
    await settle(t);
    expect(
      await env.secrets.read(AppEnvironment.googleKeyName),
      _dummyKey,
      reason: 'written to and read from the real keyring',
    );
    expect(controller.googleKeySaved, isTrue);
    expect(
      find.textContaining(_dummyKey),
      findsNothing,
      reason: 'the key is never shown',
    );
    await t.tap(find.text('Remove key'));
    await settle(t);
    expect(
      await env.secrets.read(AppEnvironment.googleKeyName),
      isNull,
      reason: 'removed again, nothing left behind',
    );
    expect(controller.googleKeySaved, isFalse);

    // A restart: close everything and open it again from the files.
    await env.db.close();
    started.reset();
    env = await AppEnvironment.open();
    controller = AppController(env);
    await controller.load();
    // ignore: avoid_print
    print('reopened in ${started.elapsedMilliseconds} ms');
    expect(
      controller.settings.travelProvider,
      TravelProvider.google,
      reason: 'the setting made before the restart',
    );
    expect(
      await env.placements.between(
        DateTime.utc(2026, 1, 1),
        DateTime.utc(2028, 1, 1),
      ),
      hasLength(1),
    );
    expect(
      await env.tasks.open(),
      hasLength(1),
      reason: 'a planned task is still open until it is done',
    );

    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(SequencerApp(controller: controller));
    await settle(t);
    await t.tap(find.text('Week').first);
    await settle(t);
    expect(
      find.text('Write report'),
      findsWidgets,
      reason: 'the planned task is on screen after a restart',
    );
    await env.db.close();
  });
}
