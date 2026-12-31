import 'dart:math';

import 'package:sequencer_core/sequencer_core.dart';

World randomEvents(Random rng) {
  final world = World();
  for (var day = 0; day < nDays; day++) {
    final n = day < 5 ? 1 + rng.nextInt(3) : rng.nextInt(2);
    for (var k = 0; k < n; k++) {
      final start = day * slotsPerDay + 18 + rng.nextInt(14);
      final len = 1 + rng.nextInt(3);
      world.occupy(
        start,
        len,
        meeting,
        rng.nextDouble() < 0.7 ? 1 : 3,
        isBig: len >= 3,
      );
    }
  }
  return world;
}

List<Item> randomItems(Random rng, {int count = 24}) {
  const durations = {
    0: [2, 3, 4, 6, 12],
    1: [1, 2, 3],
    2: [2],
    3: [1, 2, 3],
  };
  final items = <Item>[];
  for (var j = 0; j < count; j++) {
    final kind = rng.nextInt(4);
    final d = durations[kind]!;
    items.add(
      Item(
        id: 't$j',
        task: Task(
          kind: kind,
          slots: d[rng.nextInt(d.length)],
          priority: rng.nextInt(3),
          dueDay: 1 + rng.nextInt(6),
          window: rng.nextDouble() < 0.25
              ? (16 + 2 * rng.nextInt(7), 28 + 2 * rng.nextInt(7))
              : null,
          place: kind == 0 ? rng.nextInt(2) : (kind == 1 ? 1 : kind),
          shared: rng.nextDouble() < 0.1,
          after: j > 0 && (kind == 0 || kind == 1) && rng.nextDouble() < 0.2
              ? rng.nextInt(j)
              : -1,
          contexts: kind == 1 && rng.nextDouble() < 0.6
              ? const ['work']
              : const [],
        ),
      ),
    );
  }
  return items;
}
