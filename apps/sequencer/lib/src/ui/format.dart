import 'package:intl/intl.dart';
import 'package:sequencer_app/sequencer_app.dart';

import '../controller.dart';

final DateFormat _day = DateFormat('EEE d MMM');
final DateFormat _time = DateFormat('HH:mm');

String dayLabel(DateTime wall) => _day.format(wall);

String timeLabel(DateTime wall) => _time.format(wall);

String minutesLabel(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

/// "Thu 24 Dec 10:00–11:30".
String chunkLabel(AppController c, PlannedChunk chunk) {
  final a = c.wall(chunk.start);
  final b = c.wall(chunk.end);
  return '${dayLabel(a)} ${timeLabel(a)}–${timeLabel(b)}';
}

String durationLabel(int minutes) {
  if (minutes < 60) return '$minutes min';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '$h h' : '$h h $m min';
}

final DateFormat _month = DateFormat('MMMM y');
final DateFormat _long = DateFormat('EEEE d MMMM');

/// "December 2026".
String monthLabel(DateTime d) => _month.format(d);

/// "Saturday 26 December".
String longDayLabel(DateTime d) => _long.format(d);

String kindLabel(BlockKind k) => switch (k) {
  BlockKind.task => 'Planned',
  BlockKind.event => 'Calendar event',
  BlockKind.travel => 'Travel',
  BlockKind.missed => 'Missed, will be planned again',
  BlockKind.done => 'Done',
};
